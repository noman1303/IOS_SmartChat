import SwiftUI

struct LoginView: View {

    @EnvironmentObject var authVM: AuthViewModel
    @State private var isRegister = false

    var body: some View {
        VStack(spacing: 16) {

            Text("SmartChat")
                .font(.largeTitle)
                .bold()

            if isRegister {
                TextField("Name", text: $authVM.name)
                    .textFieldStyle(.roundedBorder)
            }

            TextField("Email", text: $authVM.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .textFieldStyle(.roundedBorder)

            SecureField("Password", text: $authVM.password)
                .textFieldStyle(.roundedBorder)

            if !authVM.errorMessage.isEmpty {
                Text(authVM.errorMessage)
                    .foregroundColor(.red)
            }

            Button(isRegister ? "Register" : "Login") {
                isRegister ? authVM.register() : authVM.login()
            }
            .buttonStyle(.borderedProminent)

            Button(isRegister ? "Already have account? Login" : "New user? Register") {
                isRegister.toggle()
            }
            .font(.footnote)
        }
        .padding()
    }
}
