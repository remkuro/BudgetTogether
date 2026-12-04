import SwiftUI
import FirebaseAuth
import FirebaseFirestore

// The Profile tab: shows and edits the first name, last name, and username
// that were saved at sign up (users/<their uid> in Firestore).
struct ProfileView: View {
    @State private var profile = UserProfile() // this screen's editable copy
    @State private var isLoading = true
    @State private var showSavedAlert = false

    var body: some View {
        NavigationStack {
            Form {
                // Beyond what was covered: Section groups rows in a Form under a heading.
                Section("Name") {
                    TextField("First name", text: $profile.firstName)
                    TextField("Last name", text: $profile.lastName)
                }

                Section("Username") {
                    TextField("username", text: $profile.username)
                        // Beyond what was: these two stop the keyboard from capitalizing or "fixing" the username.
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
                    ProgressView() // spinner while the profile loads (Week 14)
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sign Out") {
                        signOut() // ContentView sees the change and switches back to LoginView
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
                await loadProfile() // runs when the screen appears, and is allowed to wait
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
            // Beyond what was covered: getDocument() reads ONE document once, instead of a live @FirestoreQuery.
            let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
            if snapshot.exists { // an account made before profiles existed has none, so the fields stay empty
                // Beyond what we've covered: data(as:) converts the document's fields back into a UserProfile.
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
        profile.username = profile.username.lowercased() // store usernames in lowercase so "Mel" and "mel" match
        do {
            let data = try Firestore.Encoder().encode(profile) // converts the struct into fields
            // document(uid) = the document named with this user's uid. setData creates it the first time and replaces it after that.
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
