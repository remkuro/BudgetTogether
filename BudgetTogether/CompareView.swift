//
//  CompareView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import SwiftUI
import FirebaseFirestore

// Every item that has a price, with the lowest price found for it.
struct CompareView: View {
    // old: @Query(sort: \PriceEntry.item) private var entries: [PriceEntry] (SwiftData)
    @FirestoreQuery(collectionPath: "prices") private var entries: [PriceEntry]

    // Each item name once. Capitalized so "eggs" and "Eggs" count as the same item.
    var itemNames: [String] {
        var names: [String] = []
        for entry in entries {
            guard entry.isCopy != true else { continue } // hide personal copies made with "Add to My Purchases"
            let name = entry.item.capitalized
            if !names.contains(name) {
                names.append(name)
            }
        }
        return names
    }

    var body: some View {
        NavigationStack {
            List {
                if itemNames.isEmpty {
                    Text("Log prices on the Prices tab to compare stores here.")
                        .foregroundStyle(.secondary)
                }
                ForEach(itemNames, id: \.self) { name in
                    NavigationLink {
                        CompareItemView(itemName: name)
                    } label: {
                        HStack {
                            Text(name)
                                .font(.title3)
                            Spacer()
                            Text("from $\(lowestPrice(for: name).formatted(.number.precision(.fractionLength(2))))")
                                .foregroundStyle(.green)
                                .bold()
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Compare")
        }
    }

    func lowestPrice(for name: String) -> Double {
        let matches = entries.filter { $0.item.capitalized == name && $0.isCopy != true }
        guard let first = matches.first else {
            return 0.0
        }
        var lowest = first.price
        for match in matches {
            if match.price < lowest {
                lowest = match.price
            }
        }
        return lowest
    }
}

#Preview {
    // old: .modelContainer(PriceEntry.preview) (SwiftData sample container)
    CompareView()
}