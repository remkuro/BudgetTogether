//
//  PriceEntry.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import Foundation
import CoreLocation
import FirebaseFirestore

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

struct PriceEntry: Codable, Identifiable {
    @DocumentID var id: String?
    var item = ""
    var storeName = ""
    var categoryName = FoodCategory.produce.rawValue
    var price = 0.0
    var unit = ""
    var isOnSale = false
    var saleEnds = Date.now
    var isPurchased = false
    var quantityPurchased: Int?
    var dateLogged = Date.now
    var postedBy = ""
    var address = ""
    var latitude = 0.0
    var longitude = 0.0
    var imageURL = ""
    var isCopy: Bool? // true only on a personal copy made with "Add to My Purchases." Optional so prices saved before this feature still load.

    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var category: FoodCategory {
        return FoodCategory(rawValue: categoryName) ?? .other
    }

    var saleIsActive: Bool { // True while the sale's end date is today or later.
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
