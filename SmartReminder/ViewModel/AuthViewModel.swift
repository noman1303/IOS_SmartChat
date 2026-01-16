import Foundation
import FirebaseAuth
import FirebaseFirestore

final class AuthViewModel: ObservableObject {

    @Published var isLoggedIn: Bool = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    private var listener: AuthStateDidChangeListenerHandle?

    init() {
        listenToAuthState()
    }

    // MARK: - Auth State Listener (IMPORTANT)
    private func listenToAuthState() {
        listener = Auth.auth().addStateDidChangeListener { _, user in
            DispatchQueue.main.async {
                self.isLoggedIn = (user != nil)
            }
        }
    }
    func updatePresence(isOnline: Bool) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        var data: [String: Any] = [
            "isOnline": isOnline
        ]

        if !isOnline {
            data["lastSeen"] = Timestamp()
        }

        Firestore.firestore()
            .collection("users")
            .document(uid)
            .setData(data, merge: true)
    }
    // MARK: - Login
    func login(email: String, password: String) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }

            guard let user = result?.user else { return }

            self.createUserIfNeeded(
                uid: user.uid,
                name: email.components(separatedBy: "@").first ?? "User",
                email: email
            )
        }
    }

    // MARK: - Register
    func register(name: String, email: String, password: String) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }

            guard let user = result?.user else { return }

            self.createUserIfNeeded(
                uid: user.uid,
                name: name,
                email: email
            )
        }
    }

    // MARK: - Logout
    func logout() {
        try? Auth.auth().signOut()
    }

    // MARK: - Create User Doc
    private func createUserIfNeeded(uid: String, name: String, email: String) {
        db.collection("users")
            .document(uid)
            .setData([
                "name": name,
                "email": email,
                "isOnline": true,
                "lastSeen": Timestamp()
            ], merge: true)
    }
}
