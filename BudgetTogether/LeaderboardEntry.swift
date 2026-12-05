//
//  LeaderboardEntry.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import Foundation

struct LeaderboardEntry: Identifiable {
    var id: String { return uid }
    let uid: String
    let count: Int
}
