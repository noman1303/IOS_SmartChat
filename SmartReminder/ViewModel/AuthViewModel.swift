import FirebaseAuth
import FirebaseFirestore
import Foundation

class AuthViewModel: ObservableObject {

    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var isLoggedIn = false
    @Published var errorMessage = ""

    private let db = Firestore.firestore()
    private var authListener: AuthStateDidChangeListenerHandle?

    init() {
        // 🔥 Persistent login
        authListener = Auth.auth().addStateDidChangeListener { _, user in
            self.isLoggedIn = user != nil
        }
    }

    // MARK: - Register
    func register() {
        guard !name.isEmpty else {
            errorMessage = "Name is required"
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { result, error in

            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }

            guard let user = result?.user else { return }

            self.db.collection("users")
                .document(user.uid)
                .setData([
                    "uid": user.uid,
                    "name": self.name,
                    "email": self.email
                ])

            self.clearFields()
        }
    }

    // MARK: - Login
    func login() {
        Auth.auth().signIn(withEmail: email, password: password) { _, error in
            if let error = error {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Logout
    func logout() {
        try? Auth.auth().signOut()
        clearFields()
    }

    private func clearFields() {
        email = ""
        password = ""
        name = ""
        errorMessage = ""
    }
}
