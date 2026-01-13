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
                                chatId: makeChatId(user.id)
                            ),
                            otherUserName: user.name   // ✅ NOW MATCHES ChatView
                        )
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name)
                                .font(.headline)

                            Text(user.email)
                                .font(.caption)
                                .foregroundColor(.gray)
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
            .onAppear(perform: fetchUsers)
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
                    let data = doc.data()
                    let uid = doc.documentID

                    if uid == currentUID { return nil }

                    return UserModel(
                        id: uid,
                        name: data["name"] as? String ?? "",
                        email: data["email"] as? String ?? ""
                    )
                } ?? []
            }
    }

    // MARK: - Chat ID
    private func makeChatId(_ otherUID: String) -> String {
        let currentUID = Auth.auth().currentUser!.uid
        return [currentUID, otherUID].sorted().joined(separator: "_")
    }
}
