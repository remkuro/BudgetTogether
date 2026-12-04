//
//  UserProfile.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import Foundation
import FirebaseFirestore

// One UserProfile = one document in the Firestore collection named "users".
// The document's id is the signed-in user's uid, so each user has exactly one profile.
struct UserProfile: Codable, Identifiable {
    @DocumentID var id: String? // Firestore fills this in: it will match the user's uid
    var firstName = ""
    var lastName = ""
    var username = ""
}