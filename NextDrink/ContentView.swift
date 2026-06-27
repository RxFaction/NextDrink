//
//  ContentView.swift
//  NextDrink
//
//  Created by Josh Jovovich/RxFaction.
//  Development start: 6/22/26

import CoreLocation
import MapKit
import Observation
import SwiftUI

struct ContentView: View {
    // This object owns the location permission, GPS lookup, Apple Maps search,
    // and the display values shown in the nearest-location card.
    @State private var placeFinder = NearbyPlaceFinder()

    let taglines = [
        "The night is young!",
        "It's 5 o'clock somewhere.",
        "Where to next?",
        "Computa, spawn me a drink.",
        "Happy hour?",
        "Is the night over yet?",
        "Here we go again...",
        "🍻",
        "Is it Friday yet?",
        "Add gas stations soon?",
        "I love you!"
    ]

    // The tagline changes every few seconds while the view is on screen.
    @State private var taglineIndex = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.08),
                    Color(red: 0.10, green: 0.06, blue: 0.14),
                    Color(red: 0.03, green: 0.03, blue: 0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 28) {
                header

                nearestLocationCard

                categorySection

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 20)
        }
        .task {
            placeFinder.refreshNearbyPlace()
        }
        .task {
            await rotateTaglines()
        }
    }

    // Runs until SwiftUI cancels the task, which happens automatically when this
    // view leaves the screen. The modulo operator wraps back to the first tagline.
    func rotateTaglines() async {
        guard taglines.count > 1 else { return }

        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 3_000_000_000)

            if Task.isCancelled { return }

            withAnimation(.easeInOut) {
                taglineIndex = (taglineIndex + 1) % taglines.count
            }
        }
    }

    // MARK: - Main Screen Sections

    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NextDrink")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(taglines[taglineIndex])
                .font(.title3)
                .foregroundStyle(.white.opacity(0.72))
        }
    }

    var nearestLocationCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Nearest location")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.blue)
                        .textCase(.uppercase)

                    Text(placeFinder.placeName)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }

                Spacer()

                if placeFinder.isLoading {
                    ProgressView()
                        .tint(Color(red: 0.98, green: 0.72, blue: 0.32))
                        .controlSize(.large)
                } else {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(
                            .blue,
                            Color.white.opacity(0.16)
                        )
                }
            }

            HStack(spacing: 12) {
                detailPill(text: placeFinder.category, systemImage: "wineglass.fill")
                detailPill(text: placeFinder.distance, systemImage: "figure.walk")
            }

            Text(placeFinder.status)
                .font(.headline)
                .foregroundStyle(placeFinder.statusColor)

            VStack(spacing: 12) {
                Button {
                    placeFinder.openSelectedPlaceInMaps()
                } label: {
                    Label("Get Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .foregroundStyle(.white)
                .disabled(placeFinder.selectedPlace == nil)
                .opacity(placeFinder.selectedPlace == nil ? 0.55 : 1)

                Button {
                    placeFinder.refreshNearbyPlace()
                } label: {
                    Label("Refresh Nearby", systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 390, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
    }

    var categorySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Explore by category")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.86))

            HStack(spacing: 10) {
                ForEach(PlaceCategory.allCases) { category in
                    CategoryChip(
                        title: category.title,
                        isSelected: placeFinder.selectedCategory == category
                    ) {
                        placeFinder.selectCategory(category)
                    }
                }
            }
        }
    }

    // Shared styling for the small metadata pills inside the location card.
    func detailPill(text: String, systemImage: String) -> some View {
        Label(text, systemImage: systemImage)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white.opacity(0.88))
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.12))
            )
    }
}

// MARK: - Location And Apple Maps Search

@Observable
final class NearbyPlaceFinder: NSObject, CLLocationManagerDelegate {
    // These values are deliberately plain strings for now. They keep the beginner
    // UI simple while the MapKit/Core Location code is still small.
    var placeName = "Finding nearby spot..."
    var category = "Nearby"
    var distance = "Using your location"
    var status = "Allow location access to search Apple Maps!"
    var isLoading = false
    var selectedPlace: MKMapItem?
    var selectedCategory: PlaceCategory = .bars

    // CLLocationManager is an NSObject-based delegate API, so it is stored outside
    // Observation. SwiftUI only needs to observe the public display values above.
    @ObservationIgnored private let locationManager = CLLocationManager()

    var statusColor: Color {
        selectedPlace == nil ? .white.opacity(0.72) : .green.opacity(0.9)
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    // Entry point used by both first launch and the Refresh Nearby button.
    func refreshNearbyPlace() {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            isLoading = true
            status = "Waiting for location permission"
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            isLoading = true
            status = "Searching Apple Maps for nearby \(selectedCategory.statusDescription)"
            distance = "Using your location"
            locationManager.requestLocation()
        case .denied, .restricted:
            isLoading = false
            selectedPlace = nil
            placeName = "Location unavailable"
            category = "Permission needed"
            distance = "Enable Location Services"
            status = "Allow location in Settings to find nearby places"
        @unknown default:
            isLoading = false
            status = "Unable to read location permission, accept location access prompt."
        }
    }

    func openSelectedPlaceInMaps() {
        selectedPlace?.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }

    func selectCategory(_ category: PlaceCategory) {
        guard selectedCategory != category else { return }

        selectedCategory = category
        refreshNearbyPlace()
    }

    // Called after the user answers the permission prompt or changes permission in Settings.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        refreshNearbyPlace()
    }

    // Called when Core Location returns the current device or simulated location.
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            isLoading = false
            status = "Could not read your current location"
            return
        }

        Task {
            await searchNearbyPlaces(from: location)
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoading = false
        selectedPlace = nil
        placeName = "Location unavailable"
        category = "Try again"
        distance = "No distance yet"
        status = "Could not get your current location"
    }

    private func searchNearbyPlaces(from userLocation: CLLocation) async {
        let region = MKCoordinateRegion(
            center: userLocation.coordinate,
            latitudinalMeters: 5_000,
            longitudinalMeters: 5_000
        )
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = selectedCategory.query
        request.region = region
        request.resultTypes = .pointOfInterest

        do {
            let response = try await MKLocalSearch(request: request).start()
            let matches = response.mapItems.compactMap { item -> NearbyPlaceMatch? in
                guard let name = item.name else { return nil }

                let itemLocation = item.location
                let distanceInMeters = userLocation.distance(from: itemLocation)

                return NearbyPlaceMatch(
                    name: name,
                    category: selectedCategory.resultLabel,
                    distanceInMeters: distanceInMeters,
                    mapItem: item
                )
            }

            guard let closestMatch = matches.min(by: { $0.distanceInMeters < $1.distanceInMeters }) else {
                isLoading = false
                selectedPlace = nil
                placeName = "No nearby spots found"
                category = selectedCategory.resultLabel
                distance = "Try refreshing"
                status = "No nearby \(selectedCategory.statusDescription) found"
                return
            }

            isLoading = false
            selectedPlace = closestMatch.mapItem
            placeName = closestMatch.name
            category = closestMatch.category
            distance = formatDistance(closestMatch.distanceInMeters)
            status = "Found with Apple Maps"
        } catch {
            isLoading = false
            selectedPlace = nil
            placeName = "Search unavailable"
            category = "Apple Maps"
            distance = "Try refreshing"
            status = "Could not search for nearby \(selectedCategory.statusDescription)"
        }
    }

    private func formatDistance(_ meters: CLLocationDistance) -> String {
        let miles = meters / 1_609.344

        if miles < 0.1 {
            return "Nearby"
        } else if miles < 10 {
            return String(format: "%.1f mi away", miles)
        } else {
            return String(format: "%.0f mi away", miles)
        }
    }
}

enum PlaceCategory: String, CaseIterable, Identifiable {
    case bars
    case breweries
    case liquorStores

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bars:
            return "Bars"
        case .breweries:
            return "Breweries"
        case .liquorStores:
            return "Liquor Stores"
        }
    }

    var query: String {
        switch self {
        case .bars:
            return "bar"
        case .breweries:
            return "brewery"
        case .liquorStores:
            return "liquor store"
        }
    }

    var resultLabel: String {
        switch self {
        case .bars:
            return "Bar"
        case .breweries:
            return "Brewery"
        case .liquorStores:
            return "Liquor Store"
        }
    }

    var statusDescription: String {
        switch self {
        case .bars:
            return "bars"
        case .breweries:
            return "breweries"
        case .liquorStores:
            return "liquor stores"
        }
    }
}

// A lightweight wrapper for one Apple Maps result plus the app-specific category label.
struct NearbyPlaceMatch {
    let name: String
    let category: String
    let distanceInMeters: CLLocationDistance
    let mapItem: MKMapItem
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.blue.opacity(0.42) : Color.white.opacity(0.12))
                )
                .overlay(
                    Capsule()
                        .stroke(
                            isSelected ? Color.blue.opacity(0.95) : Color.white.opacity(0.18),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
