//
//  CompareItemView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import SwiftUI
import FirebaseFirestore

// Every store's price for one item, cheapest first.
struct CompareItemView: View {
    let itemName: String // passed in from CompareView
    // old: @Query private var entries: [PriceEntry] (SwiftData)
    @FirestoreQuery(collectionPath: "prices") private var entries: [PriceEntry]

    var matches: [PriceEntry] {
        let sameItem = entries.filter { $0.item.capitalized == itemName && $0.isCopy != true }
        // Beyond what we've covered: .sorted { } returns a new array in the order the curlies describe.
        return sameItem.sorted { $0.price < $1.price }
    }

    var body: some View {
        List {
            ForEach(matches) { entry in
                HStack {
                    VStack(alignment: .leading) {
                        Text(entry.storeName)
                            .font(.title3)
                            .bold()
                        Text("Logged \(entry.dateLogged.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if entry.saleIsActive {
                            Text("On sale until \(entry.saleEnds.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }

                    Spacer()

                    VStack(alignment: .trailing) {
                        Text("$\(entry.price.formatted(.number.precision(.fractionLength(2))))")
                            .font(.title3)
                            .bold()
                        if !entry.unit.isEmpty {
                            Text(entry.unit)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if entry.id == matches.first?.id {
                            Text("Cheapest")
                                .font(.caption)
                                .bold()
                                .foregroundStyle(.green)
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(itemName)
    }
}

#Preview {
    NavigationStack {
        CompareItemView(itemName: "Eggs")
    }
    // old: .modelContainer(PriceEntry.preview) (SwiftData sample container)
}