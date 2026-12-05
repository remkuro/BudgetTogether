import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct LoginView: View {
    @State private var isSigningUp = false
    @State private var email = ""
    @State private var password = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var username = ""
    @State private var alertMessage = ""
    @State private var alertIsPresented = false

    var formIsComplete: Bool {
        guard !email.isEmpty && password.count >= 6 else {
            return false
        }
        if isSigningUp {
            return !firstName.isEmpty && !lastName.isEmpty && !username.isEmpty
        }
        return true
    }

    var body: some View {
        VStack(spacing: 16) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 160)

            Picker("Mode", selection: $isSigningUp) {
                Text("Log In").tag(false)
                Text("Sign Up").tag(true)
            }
            .pickerStyle(.segmented)

            if isSigningUp {
                HStack {
                    TextField("First name", text: $firstName)
                    TextField("Last name", text: $lastName)
                }
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            TextField("E-mail", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("Password (6+ characters)", text: $password)

            Button(isSigningUp ? "Sign Up" : "Log In") {
                Task {
                    if isSigningUp {
                        await signUp()
                    } else {
                        await logIn()
                    }
                }
            }
            .buttonStyle(.glassProminent)
            .tint(.green)
            .font(.title2)
            .disabled(!formIsComplete)

            Spacer()
        }
        .textFieldStyle(.roundedBorder)
        .padding()
        .animation(.default, value: isSigningUp)
        .alert(alertMessage, isPresented: $alertIsPresented) {
            Button("OK") { }
        }
    }

    func signUp() async {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let profile = UserProfile(firstName: firstName, lastName: lastName, username: username.lowercased())
            let data = try Firestore.Encoder().encode(profile)
            try await Firestore.firestore().collection("users").document(result.user.uid).setData(data)
        } catch {
            print("😡 SIGN-UP ERROR: \(error.localizedDescription)")
            alertMessage = "SIGN-UP ERROR: \(error.localizedDescription)"
            alertIsPresented = true
        }
    }

    func logIn() async {
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            print("😡 LOGIN ERROR: \(error.localizedDescription)")
            alertMessage = "LOGIN ERROR: \(error.localizedDescription)"
            alertIsPresented = true
        }
    }
}

#Preview {
    LoginView()
}
