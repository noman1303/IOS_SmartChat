import Foundation
import Firebase
import FirebaseAuth

final class ChatViewModel: ObservableObject {

    @Published var messages: [MessageModel] = []
    @Published var isTyping: Bool = false

    private let chatId: String
    private let db = Firestore.firestore()

    init(chatId: String) {
        self.chatId = chatId
        listenMessages()
        listenTyping()
    }

 
    
    func sendText(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        send(text: trimmed, type: "text", url: nil)
    }

    func sendMedia(type: String, url: String) {
        send(text: nil, type: type, url: url)
    }

    
    // MARK: - CORE SEND (ORDER IS FIXED)
    private func send(text: String?, type: String, url: String?) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: [
                "senderId": uid,
                "type": type,
                "text": text as Any,
                "mediaURL": url as Any,
                "timestamp": Timestamp(),
                "status": "sent"
            ])
    }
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
            ])
    }
    // MARK: - Listen Messages
    private func listenMessages() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .order(by: "timestamp")
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("❌ Message listener:", error.localizedDescription)
                    return
                }

                self.messages = snapshot?.documents.compactMap { doc in
                    let data = doc.data()

                    let senderId = data["senderId"] as? String ?? ""
                    let status = data["status"] as? String ?? "sent"

                    // ✅ Hide scheduled messages from receiver
                    if status == "scheduled" && senderId != currentUID {
                        return nil
                    }

                    // ✅ CORRECT initializer
                    return MessageModel(
                        id: doc.documentID,
                        data: data
                    )
                } ?? []
            }
    }

    // MARK: - Typing
    func setTyping(_ typing: Bool) {
        TypingIndicatorManager.shared.setTyping(chatId: chatId, isTyping: typing)
    }

    private func listenTyping() {
        TypingIndicatorManager.shared.listen(chatId: chatId) { typing in
            DispatchQueue.main.async {
                self.isTyping = typing
            }
        }
    }
}
