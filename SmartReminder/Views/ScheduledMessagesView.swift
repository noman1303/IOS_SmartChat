import SwiftUI
import Firebase
import FirebaseAuth

struct ScheduledMessagesView: View {

    @State private var messages: [MessageModel] = []
    private let db = Firestore.firestore()

    var body: some View {
        List {
            if messages.isEmpty {
                Text("No scheduled messages")
                    .foregroundColor(.gray)
            }

            ForEach(messages) { msg in
                VStack(alignment: .leading, spacing: 6) {

                    Text(msg.text)
                        .font(.headline)

                    if let date = msg.scheduledAt {
                        Text("Scheduled at \(date.formatted(date: .abbreviated, time: .shortened))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    if let repeatType = msg.repeatType {
                        Text("Repeats: \(repeatType.capitalized)")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
                .padding(.vertical, 6)
            }
            .onDelete(perform: delete)   // ✅ FIXED
        }
        .navigationTitle("Scheduled Messages")
        .onAppear {
            fetchScheduledMessages()
        }
    }

    // MARK: - Fetch
    private func fetchScheduledMessages() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collectionGroup("messages")
            .whereField("senderId", isEqualTo: uid)
            .whereField("status", isEqualTo: "scheduled")
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("❌ Fetch scheduled error:", error.localizedDescription)
                    return
                }

                self.messages = snapshot?.documents.compactMap { doc in
                    let d = doc.data()

                    return MessageModel(
                        id: doc.documentID,
                        senderId: d["senderId"] as? String ?? "",
                        text: d["text"] as? String ?? "",
                        timestamp: Date(),
                        scheduledAt: (d["scheduledAt"] as? Timestamp)?.dateValue(),
                        status: d["status"] as? String ?? "scheduled",
                        repeatType: d["repeatType"] as? String
                    )
                } ?? []
            }
    }

    // MARK: - Delete
    private func delete(at offsets: IndexSet) {
        offsets.forEach { index in
            let message = messages[index]

            db.collectionGroup("messages")
                .whereField("text", isEqualTo: message.text)
                .whereField("status", isEqualTo: "scheduled")
                .getDocuments { snapshot, _ in
                    snapshot?.documents.first?.reference.delete()
                }
        }
    }
}
