import SwiftUI
import Firebase
import FirebaseAuth

struct ChatListView: View {

    @EnvironmentObject var authVM: AuthViewModel
    @State private var users: [UserModel] = []

    private let db = Firestore.firestore()

    var body: some View {
        NavigationStack {
            List {

                if users.isEmpty {
                    Text("No users found")
                        .foregroundColor(.gray)
                }

                ForEach(users) { user in
                    NavigationLink {
                        ChatView(
                            vm: ChatViewModel(
                                chatId: makeChatId(user.id),
                                otherUserId: user.id        // ✅ FIX 1
                            ),
                            otherUserName: user.name
                        )
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name)
                                .font(.headline)

                            if user.isOnline {
                                Text("Online")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            } else if let lastSeen = user.lastSeen {
                                Text("Last seen \(lastSeen.formatted(.relative(presentation: .named)))")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Chats")
            .toolbar {
                Button("Logout") {
                    authVM.logout()
                }
            }
            .onAppear {
                fetchUsers()
            }
        }
    }

    // MARK: - Fetch Users
    private func fetchUsers() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }

        db.collection("users")
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("❌ Fetch users error:", error.localizedDescription)
                    return
                }

                self.users = snapshot?.documents.compactMap { doc in
                    let uid = doc.documentID

                    // Skip self
                    if uid == currentUID { return nil }

                    return UserModel(
                        id: uid,
                        data: doc.data()    // ✅ FIX 2
                    )
                } ?? []
            }
    }
    // MARK: - Chat ID
    private func makeChatId(_ otherUID: String) -> String {
        let currentUID = Auth.auth().currentUser!.uid
        return [currentUID, otherUID]
            .sorted()
            .joined(separator: "_")
    }
}
