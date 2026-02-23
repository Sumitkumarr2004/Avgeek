import Foundation
import Observation

// MARK: - Spotted Log

// A single entry in the user's aircraft spotter logbook
struct SpottedLog: Identifiable, Codable {
    var id = UUID()
    let aircraftName: String
    let date: Date
}

// MARK: - Spotted History Manager

// Singleton that owns the spotter log and persists it to UserDefaults
@MainActor
@Observable
class SpottedHistoryManager {
    static let shared = SpottedHistoryManager()

    var logs: [SpottedLog] = []

    // UserDefaults key used to save and load the log
    private let key = "spotted_history_logs"

    private init() {
        loadLogs()
    }

    // Adds a new sighting to the top of the list and saves immediately
    func addLog(aircraftName: String) {
        let newLog = SpottedLog(aircraftName: aircraftName, date: Date())
        logs.insert(newLog, at: 0)
        saveLogs()
    }

    // Removes entries at the given offsets and decrements the global spotted counter
    func deleteLog(at offsets: IndexSet) {
        logs.remove(atOffsets: offsets)
        saveLogs()

        let currentTotal = UserDefaults.standard.integer(forKey: "totalAircraftSpotted")
        if currentTotal > 0 {
            UserDefaults.standard.set(max(0, currentTotal - 1), forKey: "totalAircraftSpotted")
        }
    }

    // Wipes all sightings and resets the total counter to zero
    func clearLogs() {
        logs.removeAll()
        saveLogs()
        UserDefaults.standard.set(0, forKey: "totalAircraftSpotted")
    }

    // Encodes the log array to JSON and writes it to UserDefaults
    private func saveLogs() {
        if let encoded = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    // Reads and decodes the log from UserDefaults on first launch
    private func loadLogs() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([SpottedLog].self, from: data) {
            logs = decoded
        }
    }
}
