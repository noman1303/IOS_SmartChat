import Foundation
import Firebase
import FirebaseAuth
import Combine
import AVKit
final class ChatViewModel: ObservableObject {
    
    // MARK: - Published
    @Published var messages: [MessageModel] = []
    @Published var isTyping: Bool = false
    @Published var replyingTo: MessageModel?
    @Published var otherUser: UserModel?
    
    // MARK: - Private
    private let chatId: String
    private let otherUserId: String
    private let db = Firestore.firestore()
    
    // Typing debounce
    private var typingTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    init(chatId: String, otherUserId: String) {
        self.chatId = chatId
        self.otherUserId = otherUserId
        
        listenMessages()
        listenTyping()
        listenOtherUserPresence()
    }
    
    deinit {
        typingTimer?.invalidate()
        cancellables.removeAll()
    }
    
    // MARK: - Delete Message
    func deleteMessage(_ msg: MessageModel) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        // Only sender can delete
        guard msg.senderId == uid else { return }
        
        // Only within 30 minutes
        let now = Date()
        let diff = now.timeIntervalSince(msg.timestamp)
        guard diff <= 30 * 60 else {
            print("❌ Delete window expired")
            return
        }
        
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .document(msg.id)
            .updateData([
                "isDeleted": true,
                "deletedAt": Timestamp(),
                "text": "",
                "mediaURL": ""
            ]) { error in
                if let error = error {
                    print("❌ Delete error:", error)
                } else {
                    print("✅ Message deleted successfully")
                }
            }
    }
    func listenOtherUser(userId: String) {
        db.collection("users")
            .document(userId)
            .addSnapshotListener { snapshot, _ in
                guard let data = snapshot?.data() else { return }
                self.otherUser = UserModel(id: userId, data: data)
            }
    }
    // MARK: - Send Text
    func sendText(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        var data: [String: Any] = [
            "senderId": uid,
            "text": text,
            "type": "text",
            "timestamp": Timestamp(),
            "status": "sent",
            "isDeleted": false,
            "isEdited": false
        ]
        
        if let reply = replyingTo {
            data["replyTo"] = [
                "messageId": reply.id,
                "senderId": reply.senderId,
                "text": reply.text ?? "",
                "type": reply.type
            ]
        }
        
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: data) { error in
                if let error = error {
                    print("❌ Send error:", error)
                } else {
                    print("✅ Message sent successfully")
                }
            }
        
        // Update chat's last message
        updateLastMessage(text: text, type: "text")
        
        replyingTo = nil
        setTyping(false) // Stop typing when message is sent
    }
    
    // MARK: - Send Media
    func sendMedia(type: String, url: String) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        var data: [String: Any] = [
            "senderId": uid,
            "type": type,
            "mediaURL": url,
            "timestamp": Timestamp(),
            "status": "sent"
        ]

        if let reply = replyingTo {
            data["replyTo"] = [
                "messageId": reply.id,
                "senderId": reply.senderId,
                "text": reply.text ?? "",
                "type": reply.type
            ]
        }

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: data)

        replyingTo = nil
    }
    
    // MARK: - Send Audio with Duration
    func sendAudio(url: String, duration: TimeInterval) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        var data: [String: Any] = [
            "senderId": uid,
            "type": "audio",
            "mediaURL": url,
            "duration": duration,
            "timestamp": Timestamp(),
            "status": "sent",
            "isDeleted": false,
            "isEdited": false
        ]
        
        if let reply = replyingTo {
            data["replyTo"] = [
                "messageId": reply.id,
                "senderId": reply.senderId,
                "text": reply.text ?? "",
                "type": reply.type
            ]
        }
        
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: data) { error in
                if let error = error {
                    print("❌ Audio send error:", error)
                } else {
                    print("✅ Audio sent successfully")
                }
            }
        
        // Update chat's last message
        updateLastMessage(text: "[Voice message]", type: "audio")
        
        replyingTo = nil
    }
    
    // MARK: - Edit Message
    func editMessage(messageId: String, newText: String) {
        guard !newText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .document(messageId)
            .updateData([
                "text": newText,
                "isEdited": true,
                "editedAt": Timestamp()
            ]) { error in
                if let error = error {
                    print("❌ Edit error:", error)
                } else {
                    print("✅ Message edited successfully")
                }
            }
    }
    
    // MARK: - Listen Messages
    private func listenMessages() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Message listener:", error.localizedDescription)
                    return
                }
                
                self.messages = snapshot?.documents.compactMap { doc in
                    let data = doc.data()
                    let senderId = data["senderId"] as? String ?? ""
                    let status = data["status"] as? String ?? "sent"
                    
                    // Hide scheduled messages from receiver
                    if status == "scheduled" && senderId != currentUID {
                        return nil
                    }
                    
                    return MessageModel(
                        id: doc.documentID,
                        data: data
                    )
                } ?? []
                
                // Mark messages as read
                self.markMessagesAsRead()
            }
    }
    
    // MARK: - Typing with Debounce
    func setTyping(_ typing: Bool) {
        // Cancel previous timer
        typingTimer?.invalidate()
        
        if typing {
            // Immediately set typing to true
            TypingIndicatorManager.shared.setTyping(
                chatId: chatId,
                isTyping: true
            )
            
            // Auto-reset after 3 seconds of inactivity
            typingTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
                self?.setTyping(false)
            }
        } else {
            // Set typing to false
            TypingIndicatorManager.shared.setTyping(
                chatId: chatId,
                isTyping: false
            )
        }
    }
    
    private func listenTyping() {
        TypingIndicatorManager.shared.listen(chatId: chatId) { [weak self] typing in
            DispatchQueue.main.async {
                self?.isTyping = typing
            }
        }
    }
    
    // MARK: - Presence (Online / Last Seen)
    private func listenOtherUserPresence() {
        db.collection("users")
            .document(otherUserId)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self = self, let data = snapshot?.data() else { return }
                
                DispatchQueue.main.async {
                    self.otherUser = UserModel(
                        id: self.otherUserId,
                        data: data
                    )
                }
            }
    }
    
    // MARK: - Update Last Message (for chat list)
    private func updateLastMessage(text: String, type: String) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        db.collection("chats")
            .document(chatId)
            .setData([
                "lastMessage": text,
                "lastMessageType": type,
                "lastMessageTime": Timestamp(),
                "lastMessageSenderId": uid,
                "participants": [uid, otherUserId]
            ], merge: true)
    }
    
    // MARK: - Mark Messages as Read
    private func markMessagesAsRead() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        let batch = db.batch()
        var hasUpdates = false
        
        for message in messages where message.senderId != currentUID {
            let ref = db.collection("chats")
                .document(chatId)
                .collection("messages")
                .document(message.id)
            
            batch.updateData(["status": "read"], forDocument: ref)
            hasUpdates = true
        }
        
        if hasUpdates {
            batch.commit { error in
                if let error = error {
                    print("❌ Mark read error:", error)
                }
            }
        }
    }
}
