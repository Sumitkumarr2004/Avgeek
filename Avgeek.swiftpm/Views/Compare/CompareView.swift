import SwiftUI

// MARK: - Comparison Pair

// Wraps two aircraft together so they can be pushed onto the NavigationStack as a single value
struct ComparisonPair: Hashable {
    let aircraft1: Aircraft
    let aircraft2: Aircraft
}

// MARK: - Compare View

// Root navigation container for the compare flow — hosts selection and result screens
struct Compare: View {
    @State private var selectedAircraft1: Aircraft?
    @State private var selectedAircraft2: Aircraft?
    @State private var path = NavigationPath()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                LinearGradient(
                    colors: [
                        AeroTheme.bgPage,
                    AeroTheme.bgPageDeep
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                SelectionView(
                    selectedAircraft1: $selectedAircraft1,
                    selectedAircraft2: $selectedAircraft2,
                    onCompare: {
                        if let a1 = selectedAircraft1, let a2 = selectedAircraft2 {
                            path.append(ComparisonPair(aircraft1: a1, aircraft2: a2))
                        }
                    }
                )
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(AeroTheme.skyBlue)
                    }
                    .accessibilityLabel("Close compare")
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationDestination(for: ComparisonPair.self) { pair in
                ZStack {
                    LinearGradient(
                        colors: [
                            AeroTheme.bgPage,
                            AeroTheme.bgPageDeep
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()

                    ComparisonView(
                        aircraft1: pair.aircraft1,
                        aircraft2: pair.aircraft2
                    )
                }
                .navigationTitle("Comparison")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarColorScheme(.dark, for: .navigationBar)
            }
        }
    }
}

// MARK: - Selection View

// Lets the user pick two aircraft to compare and triggers the comparison push
struct SelectionView: View {
    @Binding var selectedAircraft1: Aircraft?
    @Binding var selectedAircraft2: Aircraft?
    let onCompare: () -> Void

    @State private var showingPicker1 = false
    @State private var showingPicker2 = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 20)

            VStack(alignment: .leading, spacing: 8) {
                Spacer().frame(height: 20)
                HStack(alignment: .center, spacing: 10) {

                    Text("Compare")
                        .font(.largeTitle.bold())
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, AeroTheme.skyBlue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .accessibilityAddTraits(.isHeader)
                }

                Text("Choose aircraft to compare side by side")
                    .font(.subheadline)
                    .foregroundStyle(AeroTheme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 16) {
                SelectionCard(
                    slot: 1,
                    title: "First Aircraft",
                    aircraft: selectedAircraft1,
                    onTap: { showingPicker1 = true },
                    onClear: { withAnimation { selectedAircraft1 = nil } }
                )
                .accessibilityLabel(selectedAircraft1 != nil ? "First aircraft: \(selectedAircraft1!.name). Tap to change." : "First aircraft: not selected. Tap to select.")
                .accessibilityHint("Opens aircraft picker")

                HStack(spacing: 12) {
                    Rectangle()
                        .fill(LinearGradient(colors: [Color.clear, AeroTheme.accentIndigo.opacity(0.4)], startPoint: .leading, endPoint: .trailing))
                        .frame(height: 1)
                        .accessibilityHidden(true)

                    Text("VS")
                        .font(.caption.weight(.heavy).monospaced())
                        .foregroundStyle(AeroTheme.skyBlue)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(AeroTheme.glass)
                                .overlay(Capsule().stroke(AeroTheme.glassBorder, lineWidth: 1))
                        )
                        .accessibilityHidden(true)

                    Rectangle()
                        .fill(LinearGradient(colors: [AeroTheme.accentIndigo.opacity(0.4), Color.clear], startPoint: .leading, endPoint: .trailing))
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 24)

                SelectionCard(
                    slot: 2,
                    title: "Second Aircraft",
                    aircraft: selectedAircraft2,
                    onTap: { showingPicker2 = true },
                    onClear: { withAnimation { selectedAircraft2 = nil } }
                )
                .accessibilityLabel(selectedAircraft2 != nil ? "Second aircraft: \(selectedAircraft2!.name). Tap to change." : "Second aircraft: not selected. Tap to select.")
                .accessibilityHint("Opens aircraft picker")
            }
            .padding(.horizontal, 24)

            Spacer()

            if selectedAircraft1 != nil && selectedAircraft2 != nil {
                Button(action: onCompare) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.left.and.right")
                            .font(.callout.weight(.semibold))
                            .accessibilityHidden(true)
                        Text("Compare Now")
                            .font(.body.bold())
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(AeroTheme.premiumGradient)
                    )
                }
                .padding(.horizontal, 24)
                .buttonStyle(ScaleButtonStyle())
                .accessibilityLabel("Compare \(selectedAircraft1?.name ?? "") and \(selectedAircraft2?.name ?? "")")
                .transition(.scale.combined(with: .opacity))
            }

            Spacer().frame(height: 40)
        }
        .sheet(isPresented: $showingPicker1) {
            AircraftPickerSheet(selectedAircraft: $selectedAircraft1, excludedAircraft: selectedAircraft2)
        }
        .sheet(isPresented: $showingPicker2) {
            AircraftPickerSheet(selectedAircraft: $selectedAircraft2, excludedAircraft: selectedAircraft1)
        }
    }
}

// MARK: - Selection Card

// Card for one of the two aircraft slots — shows empty state or selected aircraft name
struct SelectionCard: View {
    let slot: Int
    let title: String
    let aircraft: Aircraft?
    let onTap: () -> Void
    var onClear: (() -> Void)? = nil

    // Each slot uses a different accent: indigo for slot 1, sky blue for slot 2
    private var accentColor: Color {
        slot == 1 ? AeroTheme.accentIndigo : AeroTheme.skyBlue
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.12))
                        .frame(width: 48, height: 48)

                    if aircraft != nil {
                        Image(systemName: "airplane")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(accentColor)
                            .accessibilityHidden(true)
                    } else {
                        Image(systemName: "plus")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(accentColor.opacity(0.5))
                            .accessibilityHidden(true)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title.uppercased())
                        .font(.caption2.weight(.bold).monospaced())
                        .foregroundStyle(accentColor.opacity(0.7))

                    if let aircraft = aircraft {
                        Text(aircraft.name)
                            .font(.headline)
                            .foregroundStyle(AeroTheme.textPrimary)
                        Text(aircraft.manufacturer)
                            .font(.subheadline)
                            .foregroundStyle(accentColor)
                    } else {
                        Text("Tap to select")
                            .font(.callout)
                            .foregroundStyle(AeroTheme.textSecondary.opacity(0.5))
                    }
                }

                Spacer()

                if aircraft != nil {
                    Button {
                        onClear?()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AeroTheme.textSecondary.opacity(0.6))
                    }
                    .accessibilityLabel("Clear \(title) selection")
                } else {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(accentColor.opacity(0.4))
                        .accessibilityHidden(true)
                }
            }
            .padding(40)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(AeroTheme.bgMedium.opacity(0.6))
                    RoundedRectangle(cornerRadius: 18)
                        .fill(AeroTheme.glass)
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(AeroTheme.glassBorder, lineWidth: 1)
                    if aircraft != nil {
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(accentColor.opacity(0.4), lineWidth: 1.5)
                    }
                }
            )
            .shadow(color: accentColor.opacity(aircraft != nil ? 0.15 : 0.05), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Aircraft Picker Sheet

// Searchable sheet that lets the user pick one aircraft, excluding the already-selected one
struct AircraftPickerSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedAircraft: Aircraft?
    var excludedAircraft: Aircraft? = nil
    @State private var searchText = ""

    // Removes the already-selected aircraft and applies the search filter
    private var filteredAircraft: [Aircraft] {
        let base = fleet.filter { $0.id != excludedAircraft?.id }
        if searchText.isEmpty {
            return base
        }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.manufacturer.localizedCaseInsensitiveContains(searchText)
        }
    }

    // Groups filtered aircraft by manufacturer, sorted alphabetically
    private var groupedAircraft: [(String, [Aircraft])] {
        let grouped = Dictionary(grouping: filteredAircraft) { $0.manufacturer }
        return grouped.sorted { $0.key < $1.key }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AeroTheme.bgDark.ignoresSafeArea()

                VStack(spacing: 0) {

                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(AeroTheme.textSecondary)
                            .accessibilityHidden(true)

                        TextField("", text: $searchText, prompt: Text("A320 or Airbus").foregroundStyle(.gray))
                            .font(.body)
                            .foregroundStyle(.white)
                            .tint(AeroTheme.accentIndigo)
                            .accessibilityLabel("Search aircraft")

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.callout)
                                    .foregroundStyle(AeroTheme.textSecondary)
                            }
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(AeroTheme.glass)
                            .overlay(
                                Capsule()
                                    .stroke(AeroTheme.glassBorder, lineWidth: 1)
                            )
                            .shadow(color: AeroTheme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)

                    if filteredAircraft.isEmpty && !searchText.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "airplane.slash")
                                .font(.largeTitle)
                                .foregroundStyle(AeroTheme.textSecondary.opacity(0.4))
                            Text("No Results Found")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(AeroTheme.textPrimary)
                            Text("Try a different aircraft name\nor manufacturer.")
                                .font(.subheadline)
                                .foregroundStyle(AeroTheme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.horizontal, 40)
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: 20) {
                                ForEach(groupedAircraft, id: \.0) { manufacturer, aircraft in
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack(spacing: 8) {
                                            Text(manufacturer.uppercased())
                                                .font(.caption.weight(.bold).monospaced())
                                                .foregroundStyle(AeroTheme.skyBlue)

                                            Rectangle()
                                                .fill(AeroTheme.skyBlue.opacity(0.2))
                                                .frame(height: 1)
                                        }
                                        .padding(.horizontal, 4)

                                        ForEach(aircraft) { item in
                                            Button {
                                                selectedAircraft = item
                                                dismiss()
                                            } label: {
                                                HStack(spacing: 14) {
                                                    Image(systemName: "airplane")
                                                        .font(.callout.weight(.semibold))
                                                        .foregroundStyle(AeroTheme.skyBlue)
                                                        .frame(width: 20)
                                                        .accessibilityHidden(true)

                                                    VStack(alignment: .leading, spacing: 3) {
                                                        Text(item.name)
                                                            .font(.subheadline.weight(.semibold))
                                                            .foregroundStyle(AeroTheme.textPrimary)
                                                        Text(item.engineType)
                                                            .font(.caption)
                                                            .foregroundStyle(AeroTheme.textSecondary)
                                                    }

                                                    Spacer()

                                                    Image(systemName: "chevron.right")
                                                        .font(.caption.weight(.semibold))
                                                        .foregroundStyle(AeroTheme.textTertiary)
                                                        .accessibilityHidden(true)
                                                }
                                                .padding(12)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 14)
                                                        .fill(AeroTheme.glass)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: 14)
                                                                .stroke(AeroTheme.glassBorder, lineWidth: 1)
                                                        )
                                                )
                                            }
                                            .buttonStyle(ScaleButtonStyle())
                                            .accessibilityLabel("\(item.name) by \(item.manufacturer). \(item.engineType).")
                                            .accessibilityHint("Tap to select this aircraft")
                                        }
                                    }
                                }

                                Spacer(minLength: 40)
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }
            }
            .navigationTitle("Select Aircraft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(AeroTheme.skyBlue)
                    }
                    .accessibilityLabel("Close aircraft picker")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        Compare()
    }
}
