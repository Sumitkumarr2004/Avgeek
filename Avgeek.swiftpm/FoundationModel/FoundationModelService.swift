import Foundation
import FoundationModels

// MARK: - Chat Error

// Possible failure modes when talking to the on-device language model
enum ChatError: Error {
    case offTopic        // model flagged the question as unrelated to aviation
    case modelFailure(Error) // model couldn't generate a response at all
}

// MARK: - Foundation Model Service

// Sends a user question about a specific aircraft to the on-device language model
struct FoundationModelService {

    static func ask(_ question: String, about aircraft: Aircraft) async -> Result<String, ChatError> {
        // Build a session with a system prompt that grounds the model in the aircraft's spec sheet
        let session = LanguageModelSession(instructions: """
            You are an enthusiastic aviation expert assistant inside an app called Avgeek.
            Answer questions about the aircraft below and general aviation topics.
            Be concise (2-4 sentences), friendly, and factual.
            Use the aircraft data below to give accurate answers.

            Aircraft: \(aircraft.name)
            Manufacturer: \(aircraft.manufacturer)
            Engine Type: \(aircraft.engineType) (\(aircraft.engineCount) engines — \(aircraft.engineModel))
            Thrust per Engine: \(aircraft.thrustPerEngine)
            Max Speed: \(aircraft.maxSpeed)
            Cruise Speed: \(aircraft.cruiseSpeed)
            Range: \(aircraft.range)
            Cruise Altitude: \(aircraft.cruiseAltitude)
            Service Ceiling: \(aircraft.serviceCeiling)
            Climb Rate: \(aircraft.climbRate)
            Fuel Capacity: \(aircraft.fuelCapacity.formattedLitres)
            Passenger Capacity: \(aircraft.passengerCapacity)
            Max Takeoff Weight: \(aircraft.maxTakeoffWeight)
            Max Landing Weight: \(aircraft.maxLandingWeight)
            Max Payload: \(aircraft.maxPayload)
            Wingspan: \(aircraft.wingspan)
            Length: \(aircraft.length)
            Height: \(aircraft.height)
            First Flight: \(aircraft.firstFlight)
            Production Years: \(aircraft.productionYears)
            Units Produced: \(aircraft.unitsProduced)
        """)

        do {
            let response = try await session.respond(to: question)
            // Strip any off-topic markers the model may have inserted before returning the text
            let cleaned = response.content
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "[OFF_TOPIC]", with: "")
                .replacingOccurrences(of: "*OFF_TOPIC*", with: "")
                .replacingOccurrences(of: "OFF_TOPIC", with: "")
                .replacingOccurrences(of: "Off-topic.", with: "")
                .replacingOccurrences(of: "Off-topic", with: "")
                .replacingOccurrences(of: "off-topic.", with: "")
                .replacingOccurrences(of: "off-topic", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            if cleaned.isEmpty {
                return .failure(.modelFailure(NSError(domain: "EmptyResponse", code: 0)))
            }

            return .success(cleaned)
        } catch {
            return .failure(.modelFailure(error))
        }
    }
}
