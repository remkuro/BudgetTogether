//
//  ContentView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/2/26.

import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @State private var signedIn = false
    @State private var authChecked = false

    var body: some View {
        Group {
            if !authChecked {
                ProgressView()
            } else if signedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .task {
            for await user in Auth.auth().authStateChanges {
                signedIn = (user != nil) 
                authChecked = true
            }
        }
    }
}

#Preview {
    ContentView()
}
