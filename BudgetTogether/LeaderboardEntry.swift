//
//  LeaderboardEntry.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import Foundation

// One LeaderboardEntry = one row of the leaderboard: a user's uid and how many prices they've logged.
// Not saved to Firestore — LeaderboardView builds these by counting PriceEntry.postedBy values.
struct LeaderboardEntry: Identifiable {
    var id: String { return uid }
    let uid: String
    let count: Int
}
