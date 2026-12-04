//
//  LeaderboardView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import SwiftUI
import FirebaseFirestore

struct LeaderboardView: View {
    @FirestoreQuery(collectionPath: "prices") private var entries: [PriceEntry]

    // How many prices each uid has posted, highest count first.
    var leaderboard: [LeaderboardEntry] {
        var counts: [String: Int] = [:]
        for entry in entries {
            guard !entry.postedBy.isEmpty else { continue } // no real user to credit this entry to
            guard entry.isCopy != true else { continue } // a personal copy isn't a new price log
            counts[entry.postedBy] = (counts[entry.postedBy] ?? 0) + 1
        }
        return counts.map { uid, count in
            return LeaderboardEntry(uid: uid, count: count)
        }.sorted { $0.count > $1.count }
    }

    var body: some View {
        NavigationStack {
            List {
                if leaderboard.isEmpty {
                    Text("No prices logged yet.")
                        .foregroundStyle(.secondary)
                }
                ForEach(leaderboard) { entry in
                    LeaderboardRowView(entry: entry)
                }
            }
            .navigationTitle("Leaderboard")
        }
    }
}

#Preview {
    LeaderboardView()
}
