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
    init() {
        FirebaseApp.configure()
        let _ = PlacesClient.provideAPIKey(Secrets.googleMapsAPIKey)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
