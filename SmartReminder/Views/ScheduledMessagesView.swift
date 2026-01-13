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

                    Text(msg.text ?? "")
                        .font(.headline)

                    Text(
                        "Scheduled at \(msg.timestamp.formatted(date: .abbreviated, time: .shortened))"
                    )
                    .font(.caption)
                    .foregroundColor(.gray)
                }
                .padding(.vertical, 6)
            }
            .onDelete(perform: delete)
        }
        .navigationTitle("Scheduled Messages")
        .onAppear(perform: fetchScheduledMessages)
    }

    // MARK: - Fetch
    private func fetchScheduledMessages() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collectionGroup("messages")
            .whereField("senderId", isEqualTo: uid)
            .whereField("status", isEqualTo: "scheduled")
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("❌ Scheduled fetch:", error.localizedDescription)
                    return
                }

                self.messages = snapshot?.documents.compactMap { doc in
                    let data = doc.data()

                    // Safety check (optional)
                    let senderId = data["senderId"] as? String ?? ""
                    if senderId != uid {
                        return nil
                    }

                    return MessageModel(
                        id: doc.documentID,
                        data: data
                    )
                } ?? []
            }
    }

    // MARK: - Delete
    private func delete(at offsets: IndexSet) {
        offsets.forEach { index in
            let msg = messages[index]

            db.collectionGroup("messages")
                .whereField("senderId", isEqualTo: msg.senderId)
                .whereField("timestamp", isEqualTo: Timestamp(date: msg.timestamp))
                .getDocuments { snap, _ in
                    snap?.documents.first?.reference.delete()
                }
        }
    }
}
