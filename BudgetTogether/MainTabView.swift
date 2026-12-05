//
//  MainTabView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import SwiftUI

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
        .tint(.green)
    }
}

#Preview {
    MainTabView()
}
