import Foundation
import SwiftUI

// MARK: - Flight Phase

// Represents each stage of a flight, including timing and educational context
enum FlightPhase: String, CaseIterable {
    case takeoff = "Takeoff"
    case climb   = "Climb"
    case cruise  = "Cruise"
    case descent = "Descent"
    case landing = "Landing"

    // SF Symbol icon for this phase
    var icon: String {
        switch self {
        case .takeoff: return "airplane.departure"
        case .climb:   return "arrow.up.right"
        case .cruise:  return "airplane"
        case .descent: return "arrow.down.right"
        case .landing: return "airplane.arrival"
        }
    }

    // Colour used in the phase progress stepper
    var color: Color {
        switch self {
        case .takeoff: return .red
        case .climb:   return .orange
        case .cruise:  return .green
        case .descent: return AeroTheme.skyBlue
        case .landing: return AeroTheme.deepViolet
        }
    }

    // How long this phase runs in the simulation (seconds)
    var duration: TimeInterval {
        switch self {
        case .takeoff: return 8.0
        case .climb:   return 14.0
        case .cruise:  return 18.0
        case .descent: return 12.0
        case .landing: return 8.0
        }
    }

    // Short aviation fact shown at the bottom of the simulator during this phase
    var educationalBlurb: String {
        switch self {
        case .takeoff:
            return "Thrust exceeds drag. The aircraft accelerates to rotation speed, then lifts off as lift exceeds weight."
        case .climb:
            return "The aircraft pitches up, trading kinetic energy for altitude. Air density decreases with height."
        case .cruise:
            return "Lift equals weight; thrust equals drag. This is the most fuel-efficient phase of flight."
        case .descent:
            return "Thrust is reduced. The aircraft descends as weight overcomes lift at lower power settings."
        case .landing:
            return "Flaps extend to increase lift at low speeds. Reverse thrust and brakes dissipate kinetic energy."
        }
    }
}

// MARK: - Simulation State

// Tracks whether the simulator is idle, running, paused, or complete
enum SimulationState {
    case idle, running, paused, completed
}

// MARK: - Flight Simulation Model

// Value-type model holding all real-time state for the active simulation
struct FlightSimulationModel {
    var aircraft: VisualizerAircraft
    var currentPhase: FlightPhase = .takeoff
    var speed: Double    = 0       // km/h
    var altitude: Double = 0       // metres
    var distance: Double = 0       // km
    var fuelRemaining: Double = 100 // percentage
    var phaseProgress: Double = 0.0 // 0–1 within the current phase
    var elapsedSeconds: Double = 0

    // MARK: - Physics Calculations

    // Air density drops exponentially with altitude using a simplified barometric formula
    var airDensity: Double {
        let seaLevel = 1.225
        return max(0.31, seaLevel * exp(-altitude / 8500.0))
    }

    // Drag force in kN, scaling with velocity squared and current air density
    var dragForce: Double {
        let v = speed / 3.6
        let refArea = aircraft.weight / 5000.0
        return aircraft.dragCoefficient * 0.5 * airDensity * v * v * refArea / 1000.0
    }

    // True when the aircraft hasn't left the runway yet (takeoff) or has touched down (landing)
    var isGrounded: Bool {
        switch currentPhase {
        case .takeoff: return phaseProgress < 0.6
        case .landing: return phaseProgress >= 0.85
        default: return false
        }
    }

    // Fuel burn rate in litres per hour, scaled by phase and engine count
    var fuelConsumptionRate: Double {
        guard !isGrounded else { return 0 }
        let phaseMultiplier: Double
        switch currentPhase {
        case .takeoff: phaseMultiplier = 1.6
        case .climb:   phaseMultiplier = 1.3
        case .cruise:  phaseMultiplier = 1.0
        case .descent: phaseMultiplier = 0.5
        case .landing: phaseMultiplier = 0.8
        }
        let baseBurn = aircraft.fuelCapacity * 0.05 * Double(aircraft.engineCount)
        return baseBurn * phaseMultiplier
    }

    // Remaining time in the current phase expressed in minutes
    var timeToComplete: Double {
        let phaseRemaining = (1.0 - phaseProgress) * currentPhase.duration
        return phaseRemaining / 60.0
    }

    // Overall flight efficiency score (0–100), penalised by speed deviation and drag
    var efficiency: Double {
        guard !isGrounded else { return 0 }
        let optSpeed  = aircraft.cruiseSpeed
        let speedEff  = max(0, 1.0 - abs(speed - optSpeed) / optSpeed)
        let dragPen   = min(1.0, dragForce / max(1, aircraft.weight / 50000.0))
        let phaseEff: Double = currentPhase == .cruise ? 1.0 : 0.72
        return max(0, min(100, (speedEff * 0.5 + (1.0 - dragPen) * 0.3 + phaseEff * 0.2) * 100))
    }

    // Total simulated flight duration in minutes
    var totalFlightMinutes: Double { 60.0 }

    // MARK: - Phase Update

    // Updates speed, altitude, and distance values based on how far through the current phase we are
    mutating func updateForPhase(progress: Double) {
        self.phaseProgress = progress

        switch currentPhase {
        case .takeoff:
            // Before liftoff: accelerate on the runway; after liftoff: pitch up and climb away
            let liftoffT = 0.6
            if progress < liftoffT {
                speed    = aircraft.rotationSpeed * (progress / liftoffT)
                altitude = 0
            } else {
                let airProgress = (progress - liftoffT) / (1.0 - liftoffT)
                speed    = aircraft.rotationSpeed + (aircraft.cruiseSpeed * 0.35 - aircraft.rotationSpeed) * airProgress
                altitude = aircraft.cruiseAltitude * 0.03 * airProgress
            }

        case .climb:
            // Smoothly interpolate from climb-out speed and low altitude up to cruise
            let startAlt = aircraft.cruiseAltitude * 0.03
            let takeoffExitSpeed = aircraft.rotationSpeed + (aircraft.cruiseSpeed * 0.35 - aircraft.rotationSpeed)
            speed    = takeoffExitSpeed + (aircraft.cruiseSpeed - takeoffExitSpeed) * progress
            altitude = startAlt + (aircraft.cruiseAltitude - startAlt) * progress

        case .cruise:
            // Maintain cruise speed and altitude; accumulate distance
            speed    = aircraft.cruiseSpeed
            altitude = aircraft.cruiseAltitude
            distance = 500 * progress

        case .descent:
            // Gradually reduce speed and altitude as power is pulled back
            speed    = aircraft.cruiseSpeed * (1.0 - progress * 0.35)
            altitude = aircraft.cruiseAltitude * (1.0 - progress * 0.80)

        case .landing:
            // Slow from approach speed to a stop and sink to the runway
            let startAlt = aircraft.cruiseAltitude * 0.20
            speed    = aircraft.cruiseSpeed * 0.65 * (1.0 - progress * 0.85)
            altitude = max(0, startAlt * (1.0 - progress))
        }
    }

    // Resets the simulation back to the start without changing the selected aircraft
    mutating func reset() {
        currentPhase  = .takeoff
        speed         = 0
        altitude      = 0
        distance      = 0
        fuelRemaining = 100
        phaseProgress = 0.0
        elapsedSeconds = 0
    }
}
