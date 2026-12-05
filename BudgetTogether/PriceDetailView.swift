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

struct PriceDetailView: View {
    @State var entry: PriceEntry
    let entries: [PriceEntry]
    @State private var storeName = ""
    @State private var priceText = ""
    @State private var quantityText = ""
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var postedByUsername = ""
    @Environment(\.dismiss) private var dismiss

    var canEdit: Bool {
        return entry.id == nil || entry.postedBy == (Auth.auth().currentUser?.uid ?? "")
    }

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
                        .keyboardType(.decimalPad) 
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
            
            Section("Location") {
                HStack {
                    Text(entry.storeName.isEmpty ? "none yet" : entry.storeName)
                    Spacer()
                    PlaceSearchButton("Find") { place in
                        entry.storeName = place.name
                        entry.address = place.address
                        entry.latitude = place.latitude
                        entry.longitude = place.longitude
                        storeName = place.name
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
        .navigationTitle(entry.item.isEmpty ? "New Price" : entry.item)
        .onAppear {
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
        .navigationBarBackButtonHidden()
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
            entry.postedBy = Auth.auth().currentUser?.uid ?? ""
        }
        Task {
            do {
                let prices = Firestore.firestore().collection("prices")
                var document = prices.document()
                if let id = entry.id {
                    document = prices.document(id)
                }
                let data = try Firestore.Encoder().encode(entry)
                try await document.setData(data)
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
        copy.id = nil
        copy.postedBy = Auth.auth().currentUser?.uid ?? ""
        copy.isPurchased = true
        copy.quantityPurchased = 1
        copy.dateLogged = Date.now
        copy.isCopy = true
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
