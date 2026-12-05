//
//  UserProfile.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import Foundation
import FirebaseFirestore

struct UserProfile: Codable, Identifiable {
    @DocumentID var id: String?
    var firstName = ""
    var lastName = ""
    var username = ""
}
