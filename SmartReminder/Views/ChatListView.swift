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
                    Text("No other users yet")
                        .foregroundColor(.gray)
                }

                ForEach(users) { user in
                    NavigationLink {
                        ChatView(
                            vm: ChatViewModel(
                                chatId: makeChatId(user.id),
                                otherUserName: user.name
                            )
                        )
                    } label: {
                        VStack(alignment: .leading) {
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
            .onAppear(perform: listenUsers)
        }
    }

    private func listenUsers() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }

        db.collection("users").addSnapshotListener { snapshot, _ in
            self.users = snapshot?.documents.compactMap { doc in
                let d = doc.data()
                let uid = d["uid"] as? String ?? ""

                if uid == currentUID { return nil }

                return UserModel(
                    id: uid,
                    name: d["name"] as? String ?? "",
                    email: d["email"] as? String ?? ""
                )
            } ?? []
        }
    }

    private func makeChatId(_ otherUID: String) -> String {
        let currentUID = Auth.auth().currentUser!.uid
        return [currentUID, otherUID].sorted().joined(separator: "_")
    }
}
