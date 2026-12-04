//
//  PriceEntry.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import Foundation
import CoreLocation
import FirebaseFirestore

// The categories used to filter the Prices tab.
enum FoodCategory: String, CaseIterable {
    case produce = "Produce"
    case meatSeafood = "Meat & Seafood"
    case dairyEggs = "Dairy & Eggs"
    case bakery = "Bakery"
    case pantry = "Pantry"
    case frozen = "Frozen"
    case snacks = "Snacks"
    case drinks = "Drinks"
    case other = "Other"

    var emoji: String {
        switch self {
        case .produce:
            return "🥦"
        case .meatSeafood:
            return "🍗"
        case .dairyEggs:
            return "🥚"
        case .bakery:
            return "🍞"
        case .pantry:
            return "🥫"
        case .frozen:
            return "🧊"
        case .snacks:
            return "🍿"
        case .drinks:
            return "🧃"
        case .other:
            return "🛒"
        }
    }
}

// One PriceEntry = one "document" in the Firestore collection named "prices".
// Like Team in Week 13: a struct that is Codable (Firestore can save it) and Identifiable (ForEach can tell entries apart).
// Every document in "prices" must match this struct.
struct PriceEntry: Codable, Identifiable {
    @DocumentID var id: String? // Firestore fills this in. nil until the entry is saved.
    var item = ""
    var storeName = ""
    var categoryName = FoodCategory.produce.rawValue
    var price = 0.0
    var unit = "" // e.g. "per lb", "each", "dozen"
    var isOnSale = false
    var saleEnds = Date.now
    var isPurchased = false // true = counts toward the budget of the person who posted it
    var quantityPurchased: Int? // how many the user bought. Optional so prices saved before this feature still load.
    var dateLogged = Date.now
    var postedBy = "" // the uid of the signed-in user who logged this price
    var address = ""
    var latitude = 0.0
    var longitude = 0.0
    var imageURL = "" // the web address of the team photo in Cloud Storage ("" = no photo yet)
    var isCopy: Bool? // true only on a personal copy made with "Add to My Purchases." Optional so prices saved before this feature still load.

    // A computed property is not saved to Firestore. Only the stored properties above are.
    var coordinate: CLLocationCoordinate2D { // the type MapKit uses for a point on a map
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var category: FoodCategory {
        return FoodCategory(rawValue: categoryName) ?? .other
    }

    // True while the sale's end date is today or later.
    var saleIsActive: Bool {
        return isOnSale && saleEnds >= Calendar.current.startOfDay(for: Date.now)
    }
}

extension PriceEntry {
    static let samples = [
        PriceEntry(item: "Eggs", storeName: "Market Basket", categoryName: FoodCategory.dairyEggs.rawValue, price: 3.49, unit: "dozen", isPurchased: true),
        PriceEntry(item: "Eggs", storeName: "Whole Foods", categoryName: FoodCategory.dairyEggs.rawValue, price: 4.99, unit: "dozen"),
        PriceEntry(item: "Chicken Thighs", storeName: "Stop & Shop", categoryName: FoodCategory.meatSeafood.rawValue, price: 2.99, unit: "per lb", isOnSale: true),
        PriceEntry(item: "Rice", storeName: "H Mart", categoryName: FoodCategory.pantry.rawValue, price: 12.99, unit: "10 lb bag")
    ]
}
