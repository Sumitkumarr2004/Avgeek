import Foundation
import CoreML
import Vision
import SwiftUI

// MARK: - Aircraft Classifier Service

// Wraps a CoreML Vision model to identify aircraft from a photo
struct AircraftClassifierService {

    // Runs the classification pipeline on a UIImage and returns the top label with its confidence
    static func classifyImage(_ image: UIImage) async -> (result: String, confidence: Double) {
        guard let ciImage = CIImage(image: image) else {
            return ("Failed to convert image", 0.0)
        }

        do {
            // Try both the compiled (.mlmodelc) and uncompiled (.mlmodel) forms of the model
            guard let modelURL = Bundle.main.url(forResource: "AircraftClassifier", withExtension: "mlmodelc")
                    ?? Bundle.main.url(forResource: "AircraftClassification", withExtension: "mlmodel") else {
                return ("Model file not found", 0.0)
            }

            let config = MLModelConfiguration()
            let mlModel = try MLModel(contentsOf: modelURL, configuration: config)
            let visionModel = try VNCoreMLModel(for: mlModel)

            return try await withCheckedThrowingContinuation { continuation in
                let request = VNCoreMLRequest(model: visionModel) { request, error in
                    if let error = error {
                        continuation.resume(returning: ("Error: \(error.localizedDescription)", 0.0))
                        return
                    }
                    guard let results = request.results as? [VNClassificationObservation],
                          let topResult = results.first else {
                        continuation.resume(returning: ("No results found", 0.0))
                        return
                    }
                    // Return the highest-confidence classification result
                    continuation.resume(returning: (topResult.identifier, Double(topResult.confidence)))
                }

                let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        } catch {
            return ("Error: \(error.localizedDescription)", 0.0)
        }
    }

    // Looks up a full Aircraft record from the fleet using a partial or full name match
    static func findAircraft(name: String) -> Aircraft? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return fleet.first { aircraft in
            aircraft.name.localizedCaseInsensitiveContains(trimmed) ||
            trimmed.localizedCaseInsensitiveContains(aircraft.name)
        }
    }
}
