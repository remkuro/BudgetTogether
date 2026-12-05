import SwiftUI
import FirebaseAuth
import FirebaseFirestore

// The Profile tab: shows and edits the first name, last name, and username
// that were saved at sign up (users/<their uid> in Firestore).
struct ProfileView: View {
    @State private var profile = UserProfile()
    @State private var isLoading = true
    @State private var showSavedAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("First name", text: $profile.firstName)
                    TextField("Last name", text: $profile.lastName)
                }

                Section("Username") {
                    TextField("username", text: $profile.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Signed in as") {
                    Text(Auth.auth().currentUser?.email ?? "")
                        .foregroundStyle(.secondary)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sign Out") {
                        signOut()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await saveProfile()
                        }
                    }
                    .disabled(profile.firstName.isEmpty || profile.lastName.isEmpty || profile.username.isEmpty)
                }
            }
            .task {
                await loadProfile()
            }
            .alert("Profile saved", isPresented: $showSavedAlert) {
                Button("OK") { }
            }
        }
    }

    func loadProfile() async {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Nobody is signed in, so there is no profile to load.")
            isLoading = false
            return
        }
        do {
            let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
            if snapshot.exists {
                profile = try snapshot.data(as: UserProfile.self)
            }
        } catch {
            print("😡 ERROR: Could not load the profile. \(error.localizedDescription)")
        }
        isLoading = false
    }

    func saveProfile() async {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Nobody is signed in, so the profile was not saved.")
            return
        }
        profile.username = profile.username.lowercased()
        do {
            let data = try Firestore.Encoder().encode(profile)
            try await Firestore.firestore().collection("users").document(uid).setData(data)
            showSavedAlert = true
        } catch {
            print("😡 ERROR: Could not save the profile. \(error.localizedDescription)")
        }
        
        
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }
}

#Preview {
    ProfileView() 
}
