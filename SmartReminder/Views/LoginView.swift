import SwiftUI

struct LoginView: View {

    @EnvironmentObject var authVM: AuthViewModel

    // UI state belongs to the VIEW
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""

    @State private var isRegistering = false

    var body: some View {
        VStack(spacing: 16) {

            Text(isRegistering ? "Register" : "Login")
                .font(.largeTitle)
                .bold()

            if isRegistering {
                TextField("Name", text: $name)
                    .textFieldStyle(.roundedBorder)
            }

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            if let error = authVM.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            Button(isRegistering ? "Register" : "Login") {
                if isRegistering {
                    authVM.register(
                        name: name,
                        email: email,
                        password: password
                    )
                } else {
                    authVM.login(
                        email: email,
                        password: password
                    )
                }
            }
            .buttonStyle(.borderedProminent)

            Button(isRegistering
                   ? "Already have an account? Login"
                   : "Don't have an account? Register") {
                isRegistering.toggle()
            }
            .font(.caption)
        }
        .padding()
    }
}
