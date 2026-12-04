//
//  PriceDetailView.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//


import SwiftUI
import MapKit
import FirebaseAuth
import FirebaseFirestore

// Add a new price or edit one. Built like DetailView in FriendsGiving (Week 11).
struct PriceDetailView: View {
    // old: let entry: PriceEntry (worked for SwiftData, but PriceEntry is a struct, so a
    // "let" can't have its properties changed in saveData() below — it needs to be @State var).
    @State var entry: PriceEntry // passed in: a price to edit, or a blank PriceEntry() to fill in
    let entries: [PriceEntry] // passed in from PricesView: every price saved so far, used to look up a store's location
    @State private var storeName = ""
    @State private var priceText = ""
    @State private var quantityText = ""
    @State private var cameraPosition: MapCameraPosition = .automatic // Part 6: the part of the world the map shows
    @State private var postedByUsername = "" // looked up from users/<postedBy> once this screen appears
    // old: @Environment(\.modelContext) private var modelContext (SwiftData's "desk" — not needed for Firestore)
    @Environment(\.dismiss) private var dismiss

    // True for a brand-new entry (no id yet) or one this signed-in user posted. False means "view only."
    var canEdit: Bool {
        return entry.id == nil || entry.postedBy == (Auth.auth().currentUser?.uid ?? "")
    }

    // Every store name already saved on a price, with no duplicates, in alphabetical order.
    var storeNames: [String] {
        var names: [String] = []
        for entry in entries {
            if !entry.storeName.isEmpty && !names.contains(entry.storeName) {
                names.append(entry.storeName)
            }
        }
        return names.sorted()
    }

    var body: some View {
        Form {
            // Beyond what we've covered: Section groups rows in a Form under a heading.
            Section("Item") {
                TextField("e.g. Eggs", text: $entry.item)
                    .disabled(!canEdit)
                Picker("Category", selection: $entry.categoryName) {
                    ForEach(FoodCategory.allCases, id: \.self) { category in
                        Text("\(category.emoji) \(category.rawValue)").tag(category.rawValue)
                    }
                }
                .disabled(!canEdit)
                if !entry.postedBy.isEmpty {
                    Text("Posted by \(postedByUsername.isEmpty ? entry.postedBy : postedByUsername)")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Price") {
                Picker("Store", selection: $entry.storeName) {
                    ForEach(storeNames, id: \.self) { name in
                        Text(name).tag(name)
                    }
                }
                .disabled(!canEdit)
                .onChange(of: entry.storeName) {
                    // Find a saved price that already used this store name, and copy its location.
                    guard let match = entries.first(where: { $0.storeName == entry.storeName }) else {
                        return
                    }
                    entry.address = match.address
                    entry.latitude = match.latitude
                    entry.longitude = match.longitude
                    showOnMap()
                }
                HStack {
                    Text("$")
                    TextField("0.00", text: $priceText)
                        .keyboardType(.decimalPad) // like .numberPad, but with a decimal point
                        .disabled(!canEdit)
                }
                TextField("Unit (e.g. per lb, each, dozen)", text: $entry.unit)
                    .disabled(!canEdit)
            }

            Section("Deal") {
                Toggle("On sale", isOn: $entry.isOnSale)
                    .disabled(!canEdit)
                if entry.isOnSale {
                    DatePicker("Sale ends", selection: $entry.saleEnds, displayedComponents: .date)
                        .disabled(!canEdit)
                }
            }
            
            // Part 6: the store name comes from a place search, not from typing
            Section("Location") {
                HStack {
                    Text(entry.storeName.isEmpty ? "none yet" : entry.storeName)
                    Spacer()
                    PlaceSearchButton("Find") { place in
                        // This closure runs after the user picks a place. Copy what we need into the entry.
                        entry.storeName = place.name
                        entry.address = place.address
                        entry.latitude = place.latitude
                        entry.longitude = place.longitude
                        storeName = place.name // keep the Picker's selection in sync with the picked place
                        showOnMap()
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(!canEdit)
                }
                Text(entry.address)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if entry.storeName != "" || entry.latitude != 0.0 || entry.longitude != 0.0 { // only show a map once we have a location
                    Map(position: $cameraPosition) {
                        Marker(entry.storeName, coordinate: entry.coordinate)
                    }
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: 12))
                    .onAppear {
                        showOnMap()
                    }
                }
            }

            Section("Budget") {
                Toggle("I bought this", isOn: $entry.isPurchased)
                    .disabled(!canEdit)
                if entry.isPurchased {
                    TextField("Quantity bought", text: $quantityText)
                        .keyboardType(.numberPad)
                        .disabled(!canEdit)
                }
            }
        }
        // viewing someone else's price: every field shown, none of them editable.
        // Disabling each control individually (instead of .disabled() on the whole Form) keeps the Form scrollable.
        .navigationTitle(entry.item.isEmpty ? "New Price" : entry.item)
        .onAppear {
            // Copy the entry's saved values into the editable fields.
            // A new, blank entry keeps this screen's starting values instead.
            guard !entry.item.isEmpty else {
                return
            }
              priceText = String(entry.price)
            if let quantityPurchased = entry.quantityPurchased {
                quantityText = String(quantityPurchased)
            }
        }
        .task(id: entry.postedBy) {
            await loadPostedByUsername()
        }
        .navigationBarBackButtonHidden() // we supply our own Cancel and checkmark buttons
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            if canEdit {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        saveData()
                    }
                    .disabled(entry.item.isEmpty || priceText.isEmpty)
                }
            } else {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add to My Purchases") {
                        addToMyPurchases()
                    }
                }
            }
        }
    }

    func saveData() {
        guard let price = Double(priceText), price > 0 else {
            print("😡 ERROR: Could not read a price greater than zero from \(priceText)")
            return
        }
        entry.price = price
        entry.quantityPurchased = entry.isPurchased ? Int(quantityText) : nil
        if entry.id == nil {
            entry.postedBy = Auth.auth().currentUser?.uid ?? "" // only stamp this once, when the entry is first created
        }
        Task {
            do {
                let prices = Firestore.firestore().collection("prices")
                var document = prices.document()  // a new document with a new, random id (used for a new entry)
                if let id = entry.id {
                    document = prices.document(id) // this entry was saved before, so use its existing document
                }
                let data = try Firestore.Encoder().encode(entry) // convert the PriceEntry struct into fields Firestore can store
                try await document.setData(data) // send it to Firestore and wait for the server to confirm
                dismiss()
            } catch {
                print("😡 ERROR: Could not save \(entry.item). \(error.localizedDescription)")
            }
        }
    }
    
    // Saves this price as a brand-new entry under the signed-in user, marked as purchased.
    // A copy is needed because Security Rules only let the original poster edit their own entry.
    func addToMyPurchases() {
        var copy = entry
        copy.id = nil // nil means "create a new document" instead of overwriting the original poster's entry
        copy.postedBy = Auth.auth().currentUser?.uid ?? ""
        copy.isPurchased = true
        copy.quantityPurchased = 1
        copy.dateLogged = Date.now // so it counts toward this month's budget
        copy.isCopy = true // so the Prices tab can hide this personal copy
        Task {
            do {
                let data = try Firestore.Encoder().encode(copy)
                try await Firestore.firestore().collection("prices").document().setData(data)
                dismiss()
            } catch {
                print("😡 ERROR: Could not add \(copy.item) to your purchases. \(error.localizedDescription)")
            }
        }
    }

    // Part 6: point the map at the team's university, showing about 750 meters around it
    func showOnMap() {
        cameraPosition = .region(MKCoordinateRegion(center: entry.coordinate, latitudinalMeters: 750, longitudinalMeters: 750))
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
    NavigationStack {
        PriceDetailView(entry: PriceEntry(item: "Eggs", storeName: "Market Basket", categoryName: FoodCategory.dairyEggs.rawValue, price: 3.49, unit: "dozen"), entries: PriceEntry.samples)
    }
}
