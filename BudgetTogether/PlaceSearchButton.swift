//
//  PlaceSearchButton.swift
//  BudgetTogether
//
//  Created by Melonie Chiu on 12/3/26.



import SwiftUI
import GooglePlacesSwift
import CoreLocation

// A button that presents a full-screen Google Places autocomplete interface
// and returns the selected place via a callback
struct PlaceSearchButton: View {
    
    let buttonText: String
    
    let onPlaceSelected: (PlaceResult) -> Void
    
    @State private var showAutocomplete = false
    
    @State private var isLoading = false
    
    @State private var errorMessage: String?
    
    init(
        _ buttonText: String = "Search for a Place",
        onPlaceSelected: @escaping (PlaceResult) -> Void
    ) {
        self.buttonText = buttonText
        self.onPlaceSelected = onPlaceSelected
    }
    
    var body: some View {
        Button {
            errorMessage = nil
            showAutocomplete = true
        } label: {
            if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
            } else {
                Label(buttonText, systemImage: "magnifyingglass")
            }
        }
        .disabled(isLoading)
        .placeAutocomplete(
            show: $showAutocomplete,
            onSelection: { suggestion, sessionToken in
                handlePlaceSelection(suggestion: suggestion, token: sessionToken)
            },
            onError: { error in
                errorMessage = error.localizedDescription
                print("Places Autocomplete Error: \(error)")
            }
        )
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }
    
    // Handles the selection of a place from autocomplete
    private func handlePlaceSelection(
        suggestion: AutocompletePlaceSuggestion,
        token: AutocompleteSessionToken
    ) {
        isLoading = true
        
        Task {
            await fetchPlaceDetails(placeID: suggestion.placeID, token: token)
        }
    }
    
    // Fetches full place details from the Places API
    private func fetchPlaceDetails(
        placeID: String,
        token: AutocompleteSessionToken
    ) async {
        let request = FetchPlaceRequest(
            placeID: placeID,
            placeProperties: [
                .displayName,
                .formattedAddress,
                .coordinate            ],
            sessionToken: token
        )
        
        let placesClient = PlacesClient.shared
        let result = await placesClient.fetchPlace(with: request)
        
        await MainActor.run {
            isLoading = false
            
            switch result {
            case .success(let place):
                let placeResult = PlaceResult(
                    id: placeID,
                    name: place.displayName ?? "Unknown Place",
                    address: place.formattedAddress ?? "No address available",
                    latitude: place.location.latitude,
                    longitude: place.location.longitude
                )
                onPlaceSelected(placeResult)
                
            case .failure(let error):
                errorMessage = "Failed to fetch place details: \(error.localizedDescription)"
            }
        }
    }
    
}

#Preview {
    PlaceSearchButton { place in
        print("Selected: \(place.name)")
        print("Address: \(place.address)")
        print("Coordinates: \(place.latitude), \(place.longitude)")
    }
    .buttonStyle(.borderedProminent)
}
