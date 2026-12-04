//
//  BUDGETVIEW.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct BudgetView: View {
    @FirestoreQuery(collectionPath: "prices") private var entries: [PriceEntry]
    // Beyond what we've covered: @AppStorage saves one small value on the device, so the goal is remembered.
    @AppStorage("monthlyGoal") private var monthlyGoal = 0.00
    
    // The signed-in user's id ("" if nobody is signed in).
    var myUserID: String {
        return Auth.auth().currentUser?.uid ?? ""
    }
    @State private var profile = UserProfile()
    @State private var showClearConfirmation = false // true while the "are you sure" dialog is showing

    // Items THIS user marked "I bought this" that were logged this month.
    var purchasesThisMonth: [PriceEntry] {
        let mine = entries.filter { entry in
            // Beyond what was covered: Calendar checks whether two dates fall in the same month.
            return entry.postedBy == myUserID && entry.isPurchased && Calendar.current.isDate(entry.dateLogged, equalTo: Date.now, toGranularity: .month)
        }
        // Beyond what we've covered: .sorted { } returns a new array in the order the curlies describe.
        return mine.sorted { $0.dateLogged > $1.dateLogged }
    }

    var spentThisMonth: Double {
        var total = 0.0
        for entry in purchasesThisMonth {
            total += entry.price * Double(entry.quantityPurchased ?? 1)
        }
        return total
    }

    var body: some View {
        NavigationStack {
            // Beyond what we've covered: Section groups rows in a List or Form under a heading.
            List {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("$\(spentThisMonth.formatted(.number.precision(.fractionLength(2))))")
                            .font(.largeTitle)
                            .bold()
                        Text("spent of your $\(Int(monthlyGoal)) goal this month")
                            .foregroundStyle(.secondary)
                        ProgressView(value: min(spentThisMonth, monthlyGoal), total: monthlyGoal)
                            .tint(spentThisMonth > monthlyGoal ? .red : .green)
                        Text(statusMessage())
                            .font(.headline)
                            .foregroundStyle(spentThisMonth > monthlyGoal ? .red : .green)
                    }
                    .padding(.vertical)
                }

                Section("Monthly goal") {
                    Stepper("Goal: $\(Int(monthlyGoal))", value: $monthlyGoal, in: 25...2000, step: 25)
                    Button("Clear This Month's Purchases", role: .destructive) {
                        showClearConfirmation = true
                    }
                }

                Section("You bought this month") {
                    if purchasesThisMonth.isEmpty {
                        Text("Nothing yet. Log a price you paid on the Prices tab and turn on \"I bought this\".")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(purchasesThisMonth) { entry in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(entry.item)
                                Text(entry.storeName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("$\((entry.price * Double(entry.quantityPurchased ?? 1)).formatted(.number.precision(.fractionLength(2))))")
                        }
                    }
                }
            }
            .navigationTitle("Welcome, \(profile.firstName)")
            .navigationSubtitle("Budget")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sign Out") {
                        signOut() // ContentView sees the change and switches back to LoginView
                    }
                }

            }
            .task {
                await loadProfile() // runs when the screen appears, so the welcome message has a name to show
            }
            .confirmationDialog("Clear this month's purchases?", isPresented: $showClearConfirmation, titleVisibility: .visible) {
                Button("Clear", role: .destructive) {
                    clearPurchasesThisMonth()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This un-marks \"I bought this\" on your prices logged this month. The prices themselves stay on the Prices tab for everyone to compare.")
            }
        }
    }

    func loadProfile() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        do {
            let snapshot = try await Firestore.firestore().collection("users").document(uid).getDocument()
            if snapshot.exists {
                profile = try snapshot.data(as: UserProfile.self)
            }
        } catch {
            print("😡 ERROR: Could not load the profile. \(error.localizedDescription)")
        }
    }

    func clearPurchasesThisMonth() {
        for entry in purchasesThisMonth {
            var entry = entry // a loop variable is a let, so copy it into a var to change its fields
            entry.isPurchased = false
            entry.quantityPurchased = nil
            guard let id = entry.id else {
                print("😡 ERROR: Tried to clear \(entry.item), which has no id.")
                continue
            }
            Task {
                do {
                    let data = try Firestore.Encoder().encode(entry)
                    try await Firestore.firestore().collection("prices").document(id).setData(data)
                } catch {
                    print("😡 ERROR: Could not clear \(entry.item). \(error.localizedDescription)")
                }
            }
        }
    }

    func statusMessage() -> String {
        let left = monthlyGoal - spentThisMonth
        guard left >= 0 else {
            return "Over budget by $\((-left).formatted(.number.precision(.fractionLength(2))))"
        }
        return "$\(left.formatted(.number.precision(.fractionLength(2)))) left to spend"
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }
}

#Preview {
    BudgetView()
}
