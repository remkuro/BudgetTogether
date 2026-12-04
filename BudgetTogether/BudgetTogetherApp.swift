//
//  BudgetTogetherApp.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/2/26.
//

import SwiftUI
import FirebaseCore
import GooglePlacesSwift

@main
struct BudgetTogetherApp: App {
    // init runs once, when the app launches, before any screen is shown.
    init() {
        FirebaseApp.configure() // connects this app to YOUR Firebase project, using GoogleService-Info.plist
        
        let _ = PlacesClient.provideAPIKey(Secrets.googleMapsAPIKey)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
