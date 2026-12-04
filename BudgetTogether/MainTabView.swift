//
//  MainTabView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import SwiftUI

// The first screen after login: a tab bar along the bottom.
// ContentView (the Firebase "front door" from Week 13) shows this in place of ListView().
// Beyond what we've covered: TabView and Tab make the bottom tab bar.
struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Budget", systemImage: "chart.pie") {
                BudgetView()
            }
            Tab("Prices", systemImage: "cart") {
                PricesView()
            }
            Tab("Compare", systemImage: "tag") {
                CompareView()
            }
            Tab("Leaderboard", systemImage: "trophy") {
                LeaderboardView()
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
        .tint(.green) // color of the selected tab
    }
}

#Preview {
    MainTabView() // Firebase previews are not reliable: test in the DeviceHub
}
