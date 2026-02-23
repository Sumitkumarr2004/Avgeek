import SwiftUI

// MARK: - Manufacturer Model

// Represents a single aircraft manufacturer with a display icon
struct Manufacturer: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
}

// MARK: - Action Card Item

// Data model for the feature cards shown on the Discover screen
struct ActionCardItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color
}

// MARK: - Data Manager

struct DataManager {

    // Curated list of manufacturers shown in the app
    static let manufacturers: [Manufacturer] = [
        Manufacturer(name: "Airbus", icon: "a.circle.fill"),
        Manufacturer(name: "Boeing", icon: "b.circle.fill"),
        Manufacturer(name: "Embraer", icon: "e.circle.fill"),
        Manufacturer(name: "Bombardier", icon: "airplane.circle"),
        Manufacturer(name: "Lockheed", icon: "star.circle.fill")
    ]

    // Quick-action cards displayed on the home / discover screen
    static let homeActions: [ActionCardItem] = [
        ActionCardItem(
            title: "Explore Aircraft",
            subtitle: "Models & comparisons",
            icon: "airplane",
            accent: AeroTheme.accentIndigo
        ),
        ActionCardItem(
            title: "Ask Aero",
            subtitle: "Learn with AI",
            icon: "brain.head.profile",
            accent: AeroTheme.deepViolet
        )
    ]
}
