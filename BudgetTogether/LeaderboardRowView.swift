//
//  LeaderboardRowView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import SwiftUI
import FirebaseFirestore

// One row of the leaderboard. A reusable view, like PriceRowView.
struct LeaderboardRowView: View {
    let entry: LeaderboardEntry // passed in from LeaderboardView
    @State private var username = "" // looked up from users/<uid> once this row appears

    var body: some View {
        HStack {
            Text(username.isEmpty ? entry.uid : username)
            Spacer()
            Text("\(entry.count) \(entry.count == 1 ? "entry" : "entries")")
                .foregroundStyle(.secondary)
        }
        .task(id: entry.uid) {
            await loadUsername()
        }
    }

    // Looks up this uid's username from users/<uid>, so the row shows a name instead of a uid.
    func loadUsername() async {
        guard !entry.uid.isEmpty else { return }
        do {
            let snapshot = try await Firestore.firestore().collection("users").document(entry.uid).getDocument()
            if snapshot.exists {
                username = try snapshot.data(as: UserProfile.self).username
            }
        } catch {
            print("😡 ERROR: Could not load the username for \(entry.uid). \(error.localizedDescription)")
        }
    }
}

#Preview {
    LeaderboardRowView(entry: LeaderboardEntry(uid: "sample-uid", count: 70))
        .padding()
}
