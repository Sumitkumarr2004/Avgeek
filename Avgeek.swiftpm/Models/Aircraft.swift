import SwiftUI
import Foundation

// MARK: - Aircraft Model

// Core data model representing a single aircraft and all its specs
struct Aircraft: Identifiable, Hashable, Sendable {
    let id = UUID()

    // Basic identification
    let name: String
    let manufacturer: String
    let model: String
    let description: String
    let engineType: String

    // Speed and range performance
    let maxSpeed: String
    let cruiseSpeed: String
    let range: String
    let serviceCeiling: String
    let climbRate: String

    // Physical dimensions
    let length: String
    let wingspan: String
    let height: String
    let wingArea: String

    // Weight figures
    let emptyWeight: String
    let maxTakeoffWeight: String
    let maxLandingWeight: String
    let maxPayload: String

    // Cabin and cargo
    let passengerCapacity: String
    let fuelCapacity: Double
    let cargoVolume: String

    // Powerplant details
    let engineModel: String
    let engineCount: Int
    let thrustPerEngine: String

    // Production history
    let firstFlight: String
    let productionYears: String
    let unitsProduced: String
    let cruiseAltitude: String
}

// MARK: - Aircraft Category

// Enum used to filter the hangar by aircraft type
enum AircraftCategory: String, CaseIterable, Identifiable {
    case all
    case commercial
    case personal
    case military
    case cargo
    case prop
    case helicopter

    var id: String { rawValue }

    // Display name shown in filter chips
    var title: String {
        switch self {
        case .all: return "All"
        case .commercial: return "Commercial"
        case .personal: return "Private"
        case .military: return "Military"
        case .cargo: return "Cargo"
        case .prop: return "Propeller"
        case .helicopter: return "Helicopter"
        }
    }

    // SF Symbol icon used alongside each category label
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .commercial: return "airplane"
        case .personal: return "airplane.circle"
        case .military: return "staroflife.shield.fill"
        case .cargo: return "box.truck.badge.clock"
        case .prop: return "airplane"
        case .helicopter: return "fanblades"
        }
    }
}

// MARK: - Double Extension

extension Double {
    // Formats a fuel capacity value as a localised string with litres suffix, e.g. "126,206 L"
    var formattedLitres: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: self)) ?? "\(Int(self))"
        return "\(formatted) L"
    }
}
