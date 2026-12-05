//
//  PricesView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct PricesView: View {
    enum PriceSort: String, CaseIterable {
        case lowest = "Lowest price"
        case highest = "Highest price"
        case newest = "Newest"
    }

    @FirestoreQuery(collectionPath: "prices") private var entries: [PriceEntry]
    @State private var sheetIsPresented = false
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var sortOrder = PriceSort.lowest

    var myUserID: String {
        return Auth.auth().currentUser?.uid ?? ""
    }

    // The entries after the category filter, the search, and the sort.
    var filteredEntries: [PriceEntry] {
        var results = entries
        results = results.filter { $0.isCopy != true } // this hides personal copies made with "Add to My Purchases"
        if selectedCategory != "All" {
            results = results.filter { $0.categoryName == selectedCategory }
        }
        if !searchText.isEmpty {
            results = results.filter { $0.item.localizedStandardContains(searchText) }
        }
   
        switch sortOrder {
        case .lowest:
            return results.sorted { $0.price < $1.price }
        case .highest:
            return results.sorted { $0.price > $1.price }
        case .newest:
            return results.sorted { $0.dateLogged > $1.dateLogged }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Category", selection: $selectedCategory) {
                        Text("All").tag("All")
                        ForEach(FoodCategory.allCases, id: \.self) { category in
                            Text("\(category.emoji) \(category.rawValue)").tag(category.rawValue)
                        }
                    }
                    Picker("Sort by", selection: $sortOrder) {
                        ForEach(PriceSort.allCases, id: \.self) { sort in
                            Text(sort.rawValue).tag(sort)
                        }
                    }
                }

                Section {
                    if filteredEntries.isEmpty {
                        Text(entries.isEmpty ? "No prices yet. Tap + to log one." : "No prices match.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(filteredEntries) { entry in
                        NavigationLink {
                            PriceDetailView(entry: entry, entries: entries)
                        } label: {
                            PriceRowView(entry: entry)
                        }
                        .swipeActions {
                            if entry.postedBy == myUserID {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    deleteData(entry)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Prices")
            .searchable(text: $searchText, prompt: "Search items")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "plus") {
                        sheetIsPresented = true
                    }
                }
            }
            .sheet(isPresented: $sheetIsPresented) {
                NavigationStack {
                    PriceDetailView(entry: PriceEntry(), entries: entries) 
                }
            }
        }
    }

    func deleteData(_ entry: PriceEntry) {
        guard let id = entry.id else {
            print("😡 ERROR: Tried to delete \(entry.item), which has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("prices").document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete \(entry.item). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    PricesView()
}
