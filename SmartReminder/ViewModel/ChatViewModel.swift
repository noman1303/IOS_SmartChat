import Firebase
import FirebaseAuth

class ChatViewModel: ObservableObject {

    @Published var messages: [MessageModel] = []

    let otherUserName: String
    private let chatId: String
    private let db = Firestore.firestore()

    init(chatId: String, otherUserName: String) {
        self.chatId = chatId
        self.otherUserName = otherUserName
        listen()
        MessageScheduler.shared.start(chatId: chatId)
    }

    deinit {
        MessageScheduler.shared.stop()
    }

    func send(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: [
                "senderId": uid,
                "text": trimmed,
                "timestamp": Timestamp(),
                "status": "sent"
            ])
    }

    func schedule(_ text: String, at date: Date) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: [
                "senderId": uid,
                "text": text,
                "timestamp": Timestamp(date: date),
                "scheduledAt": Timestamp(date: date),
                "status": "scheduled"
            ])
    }
    private func listen() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .order(by: "timestamp")
            .addSnapshotListener { snapshot, _ in

                self.messages = snapshot?.documents.compactMap { doc in
                    let d = doc.data()

                    let senderId = d["senderId"] as? String ?? ""
                    let status = d["status"] as? String ?? "sent"

                    // ✅ Hide scheduled messages from receiver
                    if status == "scheduled" && senderId != currentUID {
                        return nil
                    }

                    return MessageModel(
                        id: doc.documentID,
                        senderId: senderId,
                        text: d["text"] as? String ?? "",
                        timestamp: (d["timestamp"] as? Timestamp)?.dateValue() ?? Date(),
                        scheduledAt: (d["scheduledAt"] as? Timestamp)?.dateValue(),
                        status: status,
                        repeatType: d["repeatType"] as? String
                    )
                } ?? []
            }
    }
}
