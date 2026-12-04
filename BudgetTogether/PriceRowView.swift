//
//  PriceRowView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import SwiftUI
import FirebaseFirestore
// old: import SwiftData (not needed — this row doesn't talk to the database at all)

// One row in the Prices list. A reusable view, like CardView in Week 11.
struct PriceRowView: View {
    let entry: PriceEntry // passed in from PricesView
    @State private var postedByUsername = "" // looked up from users/<postedBy> once this row appears

    var body: some View {
        HStack {
            Text(entry.category.emoji)
                .font(.largeTitle)

            VStack(alignment: .leading) {
                Text(entry.item)
                    .font(.title3)
                    .bold()
                Text(entry.storeName)
                    .foregroundStyle(.secondary)
                Text("Posted by \(postedByUsername.isEmpty ? entry.postedBy : postedByUsername)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
                if entry.saleIsActive {
                    Text("SALE")
                        .font(.caption)
                        .bold()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .background(.red)
                        .clipShape(Capsule())
                }
            }
        }
        .task(id: entry.postedBy) {
            await loadPostedByUsername()
        }
    }

    // Looks up the poster's username from users/<postedBy>, so "Posted by" shows a name instead of a uid.
    func loadPostedByUsername() async {
        guard !entry.postedBy.isEmpty else { return }
        do {
            let snapshot = try await Firestore.firestore().collection("users").document(entry.postedBy).getDocument()
            if snapshot.exists {
                postedByUsername = try snapshot.data(as: UserProfile.self).username
            }
        } catch {
            print("😡 ERROR: Could not load the username for \(entry.postedBy). \(error.localizedDescription)")
        }
    }
}

#Preview {
    PriceRowView(entry: PriceEntry(item: "Chicken Thighs", storeName: "Stop & Shop", categoryName: FoodCategory.meatSeafood.rawValue, price: 2.99, unit: "per lb", isOnSale: true))
        .padding()
    // old: .modelContainer(for: PriceEntry.self, inMemory: true) (SwiftData preview container)
}