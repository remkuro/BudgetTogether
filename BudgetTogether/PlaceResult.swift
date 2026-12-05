//
//  PlaceResult.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import Foundation

struct PlaceResult: Identifiable, Hashable {
    let id: String 
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
}
