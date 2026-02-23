import Foundation
import SwiftUI

// MARK: - Visualizer Aircraft Model

// Lightweight aircraft model used by the flight simulator — separate from the main Aircraft type
struct VisualizerAircraft: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let manufacturer: String
    let type: String
    let category: AircraftCategory
    let weight: Double        // kg empty weight
    let maxSpeed: Double      // km/h
    let cruiseSpeed: Double   // km/h
    let rotationSpeed: Double // km/h at liftoff
    let cruiseAltitude: Double // metres
    let fuelCapacity: Double  // litres
    let dragCoefficient: Double
    let icon: String
    let color: Color
    let engineCount: Int
    let funFact: String

    // MARK: - Aircraft Category

    // Subcategory used to group aircraft in the simulator picker
    enum AircraftCategory: String {
        case commercial       = "Commercial"
        case widebody         = "Wide-body"
        case businessJet      = "Business Jet"
        case lightAircraft    = "Light Aircraft"
        case militaryFighter  = "Military Fighter"
        case militaryTransport = "Military Transport"
        case regional         = "Regional"
    }

    // Returns a colour that matches the aircraft's category for visual distinction
    var categoryColor: Color {
        switch category {
        case .commercial:        return AeroTheme.skyBlue
        case .widebody:          return AeroTheme.accentIndigo
        case .businessJet:       return Color.orange
        case .lightAircraft:     return Color.green
        case .militaryFighter:   return Color.red
        case .militaryTransport: return Color(red: 0.5, green: 0.5, blue: 0.5)
        case .regional:          return Color(red: 0.2, green: 0.7, blue: 0.7)
        }
    }

    // MARK: - Aircraft Library

    // Full list of aircraft available in the flight visualizer
    static let library: [VisualizerAircraft] = [

        VisualizerAircraft(

            name: "Boeing 737-800",
            manufacturer: "Boeing", type: "Commercial", category: .commercial,
            weight: 41145, maxSpeed: 850, cruiseSpeed: 842, rotationSpeed: 269,
            cruiseAltitude: 12500, fuelCapacity: 26020,
            dragCoefficient: 0.024, icon: "airplane", color: AeroTheme.skyBlue,
            engineCount: 2,
            funFact: "The 737 is the best-selling commercial jetliner of all time."
        ),
        VisualizerAircraft(

            name: "Boeing 787-9 Dreamliner",
            manufacturer: "Boeing", type: "Commercial", category: .commercial,
            weight: 118000, maxSpeed: 954, cruiseSpeed: 903, rotationSpeed: 287,
            cruiseAltitude: 13100, fuelCapacity: 126920,
            dragCoefficient: 0.022, icon: "airplane", color: AeroTheme.accentIndigo,
            engineCount: 2,
            funFact: "The 787's fuselage is made of 50% composite materials by weight."
        ),
        VisualizerAircraft(

            name: "Boeing 777-300ER",
            manufacturer: "Boeing", type: "Commercial", category: .commercial,
            weight: 167800, maxSpeed: 945, cruiseSpeed: 892, rotationSpeed: 296,
            cruiseAltitude: 12500, fuelCapacity: 181280,
            dragCoefficient: 0.023, icon: "airplane", color: Color.blue,
            engineCount: 2,
            funFact: "The 777 holds the record for the longest non-stop commercial flight."
        ),
        VisualizerAircraft(

            name: "Airbus A320neo",
            manufacturer: "Airbus", type: "Commercial", category: .commercial,
            weight: 44000, maxSpeed: 871, cruiseSpeed: 828, rotationSpeed: 256,
            cruiseAltitude: 12100, fuelCapacity: 26730,
            dragCoefficient: 0.025, icon: "airplane", color: AeroTheme.deepViolet,
            engineCount: 2,
            funFact: "The A320neo's LEAP engines reduce fuel burn by 20% vs older CFMs."
        ),
        VisualizerAircraft(

            name: "Airbus A350-1000",
            manufacturer: "Airbus", type: "Commercial", category: .commercial,
            weight: 142400, maxSpeed: 945, cruiseSpeed: 903, rotationSpeed: 293,
            cruiseAltitude: 13100, fuelCapacity: 156000,
            dragCoefficient: 0.021, icon: "airplane", color: Color.purple,
            engineCount: 2,
            funFact: "The A350's wings flex up to 7 metres at the tip during flight."
        ),

        VisualizerAircraft(

            name: "Airbus A380-800",
            manufacturer: "Airbus", type: "Wide-body", category: .widebody,
            weight: 277000, maxSpeed: 935, cruiseSpeed: 903, rotationSpeed: 306,
            cruiseAltitude: 13100, fuelCapacity: 323546,
            dragCoefficient: 0.028, icon: "airplane", color: AeroTheme.deepIndigo,
            engineCount: 4,
            funFact: "The A380 is the world's only full-length double-deck passenger jet, carrying up to 853 passengers."
        ),
        VisualizerAircraft(

            name: "Boeing 747-400",
            manufacturer: "Boeing", type: "Wide-body", category: .widebody,
            weight: 178756, maxSpeed: 988, cruiseSpeed: 907, rotationSpeed: 306,
            cruiseAltitude: 13100, fuelCapacity: 216840,
            dragCoefficient: 0.027, icon: "airplane", color: Color(red: 0.1, green: 0.3, blue: 0.7),
            engineCount: 4,
            funFact: "The 747 was the world's first widebody jet and carried over 3.5 billion passengers across its production life."
        ),
        VisualizerAircraft(

            name: "Boeing 747-8 Intercontinental",
            manufacturer: "Boeing", type: "Wide-body", category: .widebody,
            weight: 213000, maxSpeed: 988, cruiseSpeed: 920, rotationSpeed: 315,
            cruiseAltitude: 13140, fuelCapacity: 238610,
            dragCoefficient: 0.026, icon: "airplane", color: Color(red: 0.0, green: 0.2, blue: 0.6),
            engineCount: 4,
            funFact: "The 747-8 is the longest commercial aircraft ever built, stretching 76.3 metres – longer than a football pitch."
        ),

        VisualizerAircraft(

            name: "Gulfstream G650ER",
            manufacturer: "Gulfstream", type: "Business Jet", category: .businessJet,
            weight: 23700, maxSpeed: 982, cruiseSpeed: 956, rotationSpeed: 252,
            cruiseAltitude: 15545, fuelCapacity: 20100,
            dragCoefficient: 0.022, icon: "airplane", color: .orange,
            engineCount: 2,
            funFact: "The G650ER can fly 7,500 nautical miles non-stop — enough to connect New York to Dubai without stopping."
        ),
        VisualizerAircraft(

            name: "Bombardier Global 7500",
            manufacturer: "Bombardier", type: "Business Jet", category: .businessJet,
            weight: 23860, maxSpeed: 982, cruiseSpeed: 903, rotationSpeed: 241,
            cruiseAltitude: 15545, fuelCapacity: 20410,
            dragCoefficient: 0.020, icon: "airplane", color: Color(red: 1.0, green: 0.6, blue: 0.0),
            engineCount: 2,
            funFact: "The Global 7500 has four living spaces including a full-sized kitchen."
        ),
        VisualizerAircraft(

            name: "Cessna Citation Longitude",
            manufacturer: "Cessna", type: "Business Jet", category: .businessJet,
            weight: 11589, maxSpeed: 895, cruiseSpeed: 871, rotationSpeed: 219,
            cruiseAltitude: 14325, fuelCapacity: 9120,
            dragCoefficient: 0.023, icon: "airplane", color: Color(red: 0.9, green: 0.5, blue: 0.2),
            engineCount: 2,
            funFact: "The Citation Longitude is Cessna's largest and fastest business jet."
        ),

        VisualizerAircraft(

            name: "Cessna 172 Skyhawk",
            manufacturer: "Cessna", type: "Light Aircraft", category: .lightAircraft,
            weight: 767, maxSpeed: 302, cruiseSpeed: 226, rotationSpeed: 100,
            cruiseAltitude: 4300, fuelCapacity: 212,
            dragCoefficient: 0.032, icon: "airplane", color: .green,
            engineCount: 1,
            funFact: "More pilots have learned to fly in the Cessna 172 than any other aircraft."
        ),
        VisualizerAircraft(

            name: "Piper PA-28 Cherokee",
            manufacturer: "Piper", type: "Light Aircraft", category: .lightAircraft,
            weight: 635, maxSpeed: 260, cruiseSpeed: 212, rotationSpeed: 95,
            cruiseAltitude: 3900, fuelCapacity: 189,
            dragCoefficient: 0.033, icon: "airplane", color: Color(red: 0.3, green: 0.7, blue: 0.3),
            engineCount: 1,
            funFact: "The Cherokee's low-wing design gives pilots a great view of the ground."
        ),
        VisualizerAircraft(

            name: "Cirrus SR22",
            manufacturer: "Cirrus", type: "Light Aircraft", category: .lightAircraft,
            weight: 1021, maxSpeed: 348, cruiseSpeed: 300, rotationSpeed: 115,
            cruiseAltitude: 5200, fuelCapacity: 348,
            dragCoefficient: 0.029, icon: "airplane", color: Color(red: 0.4, green: 0.8, blue: 0.4),
            engineCount: 1,
            funFact: "The SR22 is equipped with a whole-aircraft parachute as standard."
        ),

        VisualizerAircraft(

            name: "F-16 Fighting Falcon",
            manufacturer: "Lockheed Martin", type: "Military Fighter", category: .militaryFighter,
            weight: 8570, maxSpeed: 2124, cruiseSpeed: 1100, rotationSpeed: 278,
            cruiseAltitude: 15240, fuelCapacity: 3175,
            dragCoefficient: 0.018, icon: "airplane", color: .red,
            engineCount: 1,
            funFact: "The F-16 was the first production aircraft to be intentionally aerodynamically unstable for superior agility."
        ),
        VisualizerAircraft(

            name: "F-22 Raptor",
            manufacturer: "Lockheed Martin", type: "Military Fighter", category: .militaryFighter,
            weight: 19700, maxSpeed: 2414, cruiseSpeed: 1960, rotationSpeed: 296,
            cruiseAltitude: 19812, fuelCapacity: 8200,
            dragCoefficient: 0.016, icon: "airplane", color: Color(red: 0.8, green: 0.1, blue: 0.1),
            engineCount: 2,
            funFact: "The F-22 can supercruise at Mach 1.8 without using afterburners."
        ),
        VisualizerAircraft(

            name: "F-35A Lightning II",
            manufacturer: "Lockheed Martin", type: "Military Fighter", category: .militaryFighter,
            weight: 13290, maxSpeed: 1930, cruiseSpeed: 1100, rotationSpeed: 287,
            cruiseAltitude: 15240, fuelCapacity: 8390,
            dragCoefficient: 0.017, icon: "airplane", color: Color(red: 0.9, green: 0.2, blue: 0.2),
            engineCount: 1,
            funFact: "The F-35B variant can take off and land vertically, like a helicopter."
        ),

        VisualizerAircraft(

            name: "C-130J Super Hercules",
            manufacturer: "Lockheed Martin", type: "Military Transport", category: .militaryTransport,
            weight: 34274, maxSpeed: 671, cruiseSpeed: 643, rotationSpeed: 200,
            cruiseAltitude: 8534, fuelCapacity: 26344,
            dragCoefficient: 0.030, icon: "airplane", color: Color(red: 0.55, green: 0.55, blue: 0.55),
            engineCount: 4,
            funFact: "The C-130 has been in continuous production since 1954 — longer than any other military aircraft."
        ),
        VisualizerAircraft(

            name: "C-17 Globemaster III",
            manufacturer: "Boeing", type: "Military Transport", category: .militaryTransport,
            weight: 128100, maxSpeed: 830, cruiseSpeed: 830, rotationSpeed: 250,
            cruiseAltitude: 13000, fuelCapacity: 134556,
            dragCoefficient: 0.027, icon: "airplane", color: Color(red: 0.4, green: 0.4, blue: 0.4),
            engineCount: 4,
            funFact: "A C-17 can land on a runway as short as 1,064 metres while fully loaded."
        ),

        VisualizerAircraft(

            name: "Embraer E195-E2",
            manufacturer: "Embraer", type: "Regional", category: .regional,
            weight: 28700, maxSpeed: 871, cruiseSpeed: 828, rotationSpeed: 241,
            cruiseAltitude: 12500, fuelCapacity: 18250,
            dragCoefficient: 0.026, icon: "airplane", color: Color(red: 0.2, green: 0.6, blue: 0.8),
            engineCount: 2,
            funFact: "The E195-E2 burns 25% less fuel per seat than the original E195."
        ),
        VisualizerAircraft(

            name: "Bombardier CRJ-900",
            manufacturer: "Bombardier", type: "Regional", category: .regional,
            weight: 21319, maxSpeed: 882, cruiseSpeed: 829, rotationSpeed: 235,
            cruiseAltitude: 12497, fuelCapacity: 13600,
            dragCoefficient: 0.027, icon: "airplane", color: Color(red: 0.3, green: 0.5, blue: 0.7),
            engineCount: 2,
            funFact: "The CRJ-900 is a stretched CRJ-700, adding 12 extra seats."
        )
    ]
}
