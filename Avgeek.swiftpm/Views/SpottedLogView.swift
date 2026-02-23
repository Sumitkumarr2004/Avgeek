import SwiftUI

// MARK: - Spotted Log View

// Sheet showing the user's aircraft spotting history, grouped by date
struct SpottedLogView: View {
    @State private var historyManager = SpottedHistoryManager.shared
    @Environment(\.dismiss) var dismiss
    @State private var appeared = false
    @State private var isEditing = false

    // Groups logs by date label (Today / Yesterday / N days ago / formatted date) and sorts them newest first
    private var groupedLogs: [(String, [SpottedLog])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        var groups: [String: [SpottedLog]] = [:]
        for log in historyManager.logs {
            let logDay = calendar.startOfDay(for: log.date)
            let diff = calendar.dateComponents([.day], from: logDay, to: today).day ?? 0
            let label: String
            switch diff {
            case 0:  label = "Today"
            case 1:  label = "Yesterday"
            case 2...6: label = "\(diff) days ago"
            default: label = formatter.string(from: log.date)
            }
            groups[label, default: []].append(log)
        }

        let order = ["Today", "Yesterday"]
        return groups
            .sorted { a, b in
                let ai = order.firstIndex(of: a.key) ?? 999
                let bi = order.firstIndex(of: b.key) ?? 999
                if ai != bi { return ai < bi }
                let an = Int(a.key.components(separatedBy: " ").first ?? "") ?? 9999
                let bn = Int(b.key.components(separatedBy: " ").first ?? "") ?? 9999
                return an < bn
            }
    }

    // Finds the aircraft that appears most often in the log for the stats header
    private var mostSpottedAircraft: String? {
        let counts = Dictionary(grouping: historyManager.logs, by: { $0.aircraftName })
            .mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key
    }
    // Number of aircraft spotted today, used in the stats tile
    private var todayCount: Int {
        let cal = Calendar.current
        return historyManager.logs.filter { cal.isDateInToday($0.date) }.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [AeroTheme.bgPage, AeroTheme.bgPageDeep],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                if historyManager.logs.isEmpty {
                    emptyState
                } else {
                    logContent
                }
            }
            .navigationTitle("Spotted Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundStyle(AeroTheme.textSecondary)
                    }
                    .accessibilityLabel("Close spotted log")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if !historyManager.logs.isEmpty {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                isEditing.toggle()
                            }
                        } label: {
                            Text(isEditing ? "Done" : "Edit")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(isEditing ? AeroTheme.skyBlue : AeroTheme.textSecondary)
                        }
                        .accessibilityLabel(isEditing ? "Done editing" : "Edit spotted log")
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.45)) { appeared = true }
        }
    }

    // MARK: Log Content

    // Scrollable list of date sections, each showing its sightings
    private var logContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                statsHeader
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)
                    .animation(.easeOut(duration: 0.4), value: appeared)

                VStack(spacing: 24) {
                    ForEach(Array(groupedLogs.enumerated()), id: \.element.0) { idx, group in
                        logSection(title: group.0, logs: group.1, index: idx)
                    }
                }
                .padding(.horizontal, 20)
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.45).delay(0.1), value: appeared)

                Spacer(minLength: 60)
            }
        }
    }

    // MARK: Stats Header

    // Total spotted, today's count, and most-spotted aircraft shown at the top of the log
    private var statsHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                StatTile(
                    value: "\(historyManager.logs.count)",
                    label: "Total Spotted",
                    icon: "airplane.circle.fill",
                    color: AeroTheme.accentIndigo
                )
                StatTile(
                    value: "\(todayCount)",
                    label: "Today",
                    icon: "sun.horizon.fill",
                    color: AeroTheme.statusWarning
                )
            }

            if let fav = mostSpottedAircraft {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(AeroTheme.accentIndigo.opacity(0.2))
                            .frame(width: 34, height: 34)
                        Image(systemName: "crown.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AeroTheme.deepViolet)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MOST SPOTTED")
                            .font(.system(.caption2, design: .monospaced).weight(.heavy))
                            .foregroundStyle(AeroTheme.textSecondary.opacity(0.6))
                            .tracking(1.2)
                        Text(fav)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                    Spacer()
                    let count = historyManager.logs.filter { $0.aircraftName == fav }.count
                    Text("\(count)×")
                        .font(.system(.body, design: .rounded).weight(.heavy))
                        .foregroundStyle(AeroTheme.deepViolet)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AeroTheme.bgMedium.opacity(0.5))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(AeroTheme.deepViolet.opacity(0.3), lineWidth: 1))
                )
            }
        }
    }

    // Renders one date group — header label with count badge, then a list of SpottedLogRows
    private func logSection(title: String, logs: [SpottedLog], index: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(.caption2, design: .monospaced).weight(.heavy))
                    .foregroundStyle(AeroTheme.skyBlue)
                    .tracking(0.8)
                Rectangle()
                    .fill(AeroTheme.skyBlue.opacity(0.2))
                    .frame(height: 1)
                Text("\(logs.count)")
                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                    .foregroundStyle(AeroTheme.skyBlue)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Capsule().fill(AeroTheme.skyBlue.opacity(0.12)))
            }

            VStack(spacing: 8) {
                ForEach(Array(logs.enumerated()), id: \.element.id) { rowIdx, log in
                    SpottedLogRow(
                        log: log,
                        index: index * 10 + rowIdx,
                        isEditing: isEditing,
                        onDelete: {
                            if let idx = historyManager.logs.firstIndex(where: { $0.id == log.id }) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                                    historyManager.deleteLog(at: IndexSet([idx]))
                                }
                            }
                        }
                    )
                    .contextMenu {
                        Button(role: .destructive) {
                            if let idx = historyManager.logs.firstIndex(where: { $0.id == log.id }) {
                                withAnimation { historyManager.deleteLog(at: IndexSet([idx])) }
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    // MARK: Empty State

    // Shown when the user hasn't spotted any aircraft yet
    private var emptyState: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .stroke(AeroTheme.accentIndigo.opacity(0.08 + Double(i) * 0.04), lineWidth: 1.5)
                        .frame(width: CGFloat(80 + i * 44), height: CGFloat(80 + i * 44))
                        .scaleEffect(appeared ? 1 : 0.6)
                        .animation(.easeOut(duration: 0.6).delay(Double(i) * 0.12), value: appeared)
                }
                ZStack {
                    Circle()
                        .fill(AeroTheme.accentIndigo.opacity(0.15))
                        .frame(width: 72, height: 72)
                    Image(systemName: "camera.metering.unknown")
                        .font(.title.weight(.medium))
                        .foregroundStyle(
                            LinearGradient(colors: [AeroTheme.accentIndigo, AeroTheme.skyBlue],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                }
                .scaleEffect(appeared ? 1 : 0.5)
                .animation(.spring(response: 0.5, dampingFraction: 0.65).delay(0.1), value: appeared)
            }

            VStack(spacing: 8) {
                Text("No Aircraft Spotted Yet")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                Text("Use the Identify Aircraft feature\nto start building your logbook.")
                    .font(.subheadline)
                    .foregroundStyle(AeroTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 10)
            .animation(.easeOut(duration: 0.4).delay(0.3), value: appeared)

            HStack(spacing: 10) {
                Image(systemName: "lightbulb.fill")
                    .font(.subheadline)
                    .foregroundStyle(AeroTheme.statusCaution)
                Text("Point your camera at any aircraft and tap Identify to log it.")
                    .font(.caption)
                    .foregroundStyle(AeroTheme.textSecondary)
                    .lineSpacing(3)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AeroTheme.glass)
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(AeroTheme.statusCaution.opacity(0.15), lineWidth: 1))
            )
            .padding(.horizontal, 32)
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.4).delay(0.45), value: appeared)

            Spacer()
        }
    }
}

// MARK: - Supporting Views

// A single square stat tile with an icon, value, and label
private struct StatTile: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(color)
                    .accessibilityHidden(true)
            }
            Text(value)
                .font(.system(.title2, design: .rounded).weight(.heavy))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(.caption2, design: .monospaced).weight(.bold))
                .foregroundStyle(AeroTheme.textSecondary)
                .tracking(0.5)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AeroTheme.bgMedium.opacity(0.6))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .stroke(color.opacity(0.2), lineWidth: 1))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

// One row in the spotted log — shows aircraft name, inferred manufacturer badge, and time
private struct SpottedLogRow: View {
    let log: SpottedLog
    let index: Int
    let isEditing: Bool
    let onDelete: () -> Void

    @State private var appeared = false

    private let accentColor = AeroTheme.skyBlue

    // Infers a manufacturer name from the aircraft name string for the badge label
    private var manufacturerBadge: String {
        let name = log.aircraftName.lowercased()
        if name.contains("boeing") || name.contains("737") || name.contains("747") || name.contains("787") { return "Boeing" }
        if name.contains("airbus") || name.contains("a320") || name.contains("a380") || name.contains("a350") { return "Airbus" }
        if name.contains("cessna") { return "Cessna" }
        if name.contains("piper")  { return "Piper" }
        return "Aircraft"
    }

    private var timeString: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: log.date)
    }

    var body: some View {
        HStack(spacing: 14) {
            if isEditing {
                Button(action: onDelete) {
                    ZStack {
                        Circle()
                            .fill(AeroTheme.statusError)
                            .frame(width: 22, height: 22)
                        Image(systemName: "minus")
                            .font(.caption.weight(.heavy))
                            .foregroundStyle(.white)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityLabel("Delete \(log.aircraftName)")
                .transition(.scale.combined(with: .opacity))
            }

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(accentColor.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "airplane")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(log.aircraftName)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(manufacturerBadge)
                        .font(.system(.caption2, design: .monospaced).weight(.heavy))
                        .foregroundStyle(accentColor)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Capsule().fill(accentColor.opacity(0.12)))

                    Circle()
                        .fill(AeroTheme.textSecondary.opacity(0.3))
                        .frame(width: 3, height: 3)

                    Text(timeString)
                        .font(.caption)
                        .foregroundStyle(AeroTheme.textSecondary)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(AeroTheme.bgMedium.opacity(0.5))
                RoundedRectangle(cornerRadius: 16)
                    .fill(AeroTheme.glass)
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AeroTheme.glassBorder, lineWidth: 1)
                HStack {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(accentColor.opacity(0.6))
                        .frame(width: 3)
                    Spacer()
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash.fill")
            }
        }
        .scaleEffect(appeared ? 1 : 0.96)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)
                .delay(Double(index % 6) * 0.04)) {
                appeared = true
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(log.aircraftName). Spotted \(timeString). Manufacturer: \(manufacturerBadge).")
    }
}

#Preview {
    let manager = SpottedHistoryManager.shared
    let now = Date()
    let cal = Calendar.current

    manager.logs = [
        SpottedLog(id: UUID(), aircraftName: "Boeing 737-800", date: now.addingTimeInterval(-60 * 5)),
        SpottedLog(id: UUID(), aircraftName: "Airbus A320neo", date: now.addingTimeInterval(-60 * 42)),
        SpottedLog(id: UUID(), aircraftName: "Boeing 787 Dreamliner", date: now.addingTimeInterval(-60 * 90)),
        SpottedLog(id: UUID(), aircraftName: "Airbus A380", date: cal.date(byAdding: .day, value: -1, to: now)!.addingTimeInterval(-60 * 20)),
        SpottedLog(id: UUID(), aircraftName: "Cessna 172 Skyhawk", date: cal.date(byAdding: .day, value: -1, to: now)!.addingTimeInterval(-60 * 75)),
        SpottedLog(id: UUID(), aircraftName: "Boeing 747-400", date: cal.date(byAdding: .day, value: -3, to: now)!),
        SpottedLog(id: UUID(), aircraftName: "Airbus A350-900", date: cal.date(byAdding: .day, value: -3, to: now)!.addingTimeInterval(-60 * 30)),
        SpottedLog(id: UUID(), aircraftName: "Boeing 737-800", date: cal.date(byAdding: .day, value: -5, to: now)!),
    ]

    return SpottedLogView()
}
