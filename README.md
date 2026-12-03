# NextDrink

<p align="center">
  <img src="NextDrink/Assets.xcassets/AppIcon.appiconset/NextDrinkIcon.png" width="180" alt="NextDrink app icon: a neon cocktail glass and citrus slice">
</p>

<p align="center">
  <strong>Find the closest place for your next drink.</strong><br>
  A location-aware iOS app that searches Apple Maps for nearby bars, breweries, and liquor stores.
</p>

## About

NextDrink answers a simple question: **where should we go next?** The app uses the device's current location and Apple Maps search to find the nearest matching venue. Results are presented in a focused, nightlife-inspired interface with the venue name, category, straight-line distance estimate, and a shortcut to driving directions in Apple Maps.

The app is intentionally lightweight. It does not require an account, a custom backend, or third-party mapping credentials.

## Features

- Finds the nearest relevant venue using the device's current location
- Searches three categories: **Bars**, **Breweries**, and **Liquor Stores**
- Shows the venue name, category, and a human-readable distance
- Opens turn-by-turn driving directions in Apple Maps
- Refreshes the current search on demand
- Rotates playful taglines on the home screen
- Handles location permission, unavailable-location, empty-result, and search-error states
- Includes a bundled `CameronPark.gpx` route for repeatable location testing in Xcode

## Screenshots

The interface is a single, dark-themed dashboard with a nearest-location card, category controls, and directions/refresh actions.

> Screenshots are not committed yet. The project currently targets iOS 26.5 and requires a compatible simulator or device to capture the running UI. See [Adding screenshots](#adding-screenshots) below.

## How it works

1. `CLLocationManager` requests when-in-use location access and obtains the current location.
2. `MKLocalSearch` searches a 5 km region for the selected category.
3. The app calculates the distance from the user to every result and selects the closest match.
4. SwiftUI updates the result card through the Observation framework.
5. **Get Directions** opens the selected `MKMapItem` in Apple Maps using driving directions.

Location data is used at runtime to perform the nearby search. NextDrink currently has no backend, analytics service, advertising SDK, or third-party dependency.

## Tech stack

| Area | Technology |
|---|---|
| Language | Swift |
| UI | SwiftUI |
| State observation | Observation (`@Observable`) |
| Location | Core Location (`CLLocationManager`) |
| Place search and directions | MapKit (`MKLocalSearch`, `MKMapItem`) |
| Concurrency | Swift structured concurrency (`async`/`await`, `Task`) |
| IDE and build system | Xcode |
| Dependencies | Apple system frameworks only; no external packages |

## Requirements

- Xcode with the iOS 26.5 SDK or newer
- iPhone or iPad running iOS/iPadOS 26.5 or newer, or a compatible simulator
- Location Services enabled
- Network access for Apple Maps search

## Getting started

1. Clone the repository:

   ```bash
   git clone <your-repository-url>
   cd NextDrink
   ```

2. Open `NextDrink.xcodeproj` in Xcode.
3. Select the **NextDrink** scheme and a compatible iPhone or iPad destination.
4. Build and run with <kbd>⌘R</kbd>.
5. Choose **Allow While Using App** when prompted for location access.

No API keys or environment variables are required.

## Testing with a simulated location

The repository includes `NextDrink/CameronPark.gpx` for deterministic development and demos.

1. Run NextDrink from Xcode.
2. In Xcode, choose **Debug → Simulate Location**.
3. Select **CameronPark**.
4. Tap **Refresh Nearby** or choose a category to run another search.

Apple Maps results may vary over time because they come from the live MapKit search service.

## Project structure

```text
NextDrink/
├── NextDrinkApp.swift      # App entry point
├── ContentView.swift       # UI, location handling, and MapKit search
├── CameronPark.gpx         # Simulated development location
└── Assets.xcassets/
    └── AppIcon.appiconset/ # NextDrink icon artwork
```

## Location permission

NextDrink needs when-in-use location permission to find nearby venues. If permission is denied, enable it from:

**Settings → Privacy & Security → Location Services → NextDrink → While Using the App**

## Adding screenshots

Once a compatible simulator or device is available:

1. Capture the home screen with a populated result.
2. Add the image as `docs/screenshots/home.png`.
3. Replace the note in the [Screenshots](#screenshots) section with:

   ```html
   <p align="center">
     <img src="docs/screenshots/home.png" width="320" alt="NextDrink showing the nearest bar">
   </p>
   ```

Avoid committing screenshots that expose a private home or work location.

## Current scope

NextDrink is an early-stage, single-screen app. Venue details, favorites, custom search radius, richer routing options, automated tests, and App Store distribution metadata are not yet included.

## Contributing

Issues and pull requests are welcome. Keep changes focused, follow the existing SwiftUI style, and verify location-permission and search-error states on a device or simulator before submitting UI changes.

## License

No license has been added yet. Until one is provided, the source remains under the repository owner's default copyright.
