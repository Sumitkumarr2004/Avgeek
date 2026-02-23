import SwiftUI

// MARK: - Hangar View

// Browsable grid of all aircraft, with search and category filter controls
struct Hangar: View {

    @State private var searchText = ""
    @State private var selectedCategory: AircraftCategory = .all
    @State private var showCompare = false

    // MARK: Filtered Aircraft

    // Applies the active category filter and search text to the alphabetically sorted fleet
    private var filteredAircraft: [Aircraft] {
        let sortedFleet = fleet.sorted { $0.name < $1.name }

        return sortedFleet.filter { plane in
            let matchesCategory: Bool = {
                switch selectedCategory {
                case .all:
                    return true
                case .commercial:
                    return plane.engineType == "Jet" &&
                    ["Boeing", "Airbus", "Embraer"].contains(plane.manufacturer)
                case .personal:
                    return ["Cessna", "Bombardier"].contains(plane.manufacturer)
                case .military:
                    return plane.engineType == "Military"
                case .cargo:
                    return plane.engineType == "Cargo"
                case .prop:
                    return plane.engineType == "Prop"
                case .helicopter:
                    return plane.engineType == "Helicopter"
                }
            }()

            let matchesSearch =
                searchText.isEmpty ||
                plane.name.localizedCaseInsensitiveContains(searchText) ||
                plane.manufacturer.localizedCaseInsensitiveContains(searchText)

            return matchesCategory && matchesSearch
        }
    }

    // Returns a contextual emoji based on engine type and manufacturer for the card thumbnail
    private func getAircraftEmoji(for aircraft: Aircraft) -> String {
        if aircraft.engineType == "Military"   { return "⚔️" }
        if aircraft.engineType == "Cargo"      { return "📦" }
        if aircraft.engineType == "Helicopter" { return "🚁" }
        if aircraft.engineType == "Prop"       { return "✈️" }
        if aircraft.manufacturer == "Airbus"   { return "✈️" }
        if aircraft.manufacturer == "Boeing"   { return "🛫" }
        if aircraft.manufacturer == "Gulfstream" || aircraft.manufacturer == "Bombardier" || aircraft.manufacturer == "Cessna" || aircraft.manufacturer == "Dassault" || aircraft.manufacturer == "Embraer" { return "🛩️" }
        return "✈️"
    }

    var body: some View {
        ZStack {
            SkyBackground()

            VStack(spacing: 0) {
                // MARK: Search & Filter Header

                VStack(spacing: 16) {
                    HStack(alignment: .center) {
                        Text("Hangar")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, AeroTheme.skyBlue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        Spacer()

                        // Opens the side-by-side aircraft comparison sheet
                        Button {
                            showCompare = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.left.arrow.right.circle.fill")
                                    .font(.body.weight(.semibold))
                                Text("Compare")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(AeroTheme.premiumGradient)
                            )
                        }
                    }
                    .padding(.horizontal, 24)

                    // Search bar — filters by aircraft name or manufacturer
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(AeroTheme.textSecondary)

                        TextField(
                            "",
                            text: $searchText,
                            prompt: Text("Airbus A320").foregroundStyle(.gray)
                        )
                        .font(.body)
                        .foregroundStyle(.white)
                        .tint(AeroTheme.accentIndigo)

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.body)
                                    .foregroundStyle(AeroTheme.textSecondary)
                            }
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
                    .padding(.horizontal, 24)

                    // Horizontally scrollable category filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(AircraftCategory.allCases) { category in
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        selectedCategory = category
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: category.icon)
                                            .font(.subheadline.weight(.bold))
                                        Text(category.title)
                                            .font(.subheadline.weight(.semibold))
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .foregroundStyle(selectedCategory == category ? .white : AeroTheme.textSecondary)
                                    .background(
                                        ZStack {
                                            if selectedCategory == category {
                                                Capsule()
                                                    .fill(AeroTheme.premiumGradient)
                                            } else {
                                                Capsule()
                                                    .fill(AeroTheme.glass)
                                                    .overlay(
                                                        Capsule()
                                                            .stroke(AeroTheme.glassBorder, lineWidth: 1)
                                                    )
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 10)
                    }
                }
                .padding(.top, 5)
                .padding(.bottom, 10)

                // MARK: Aircraft Grid

                if filteredAircraft.isEmpty {
                    // Empty state shown when search or filter yields no results
                    Spacer()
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
                    .padding(.horizontal, 40)
                    Spacer()
                } else {
                    // Two-column lazy grid for the aircraft cards
                    ScrollView(showsIndicators: false) {
                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 20), GridItem(.flexible(), spacing: 20)],
                            spacing: 20
                        ) {
                            ForEach(filteredAircraft) { plane in
                                NavigationLink(destination: AircraftDetailView(aircraft: plane)) {
                                    AircraftCard(plane: plane, emoji: getAircraftEmoji(for: plane))
                                }
                                .buttonStyle(HangarScaleButtonStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                        Spacer().frame(height: 100)
                    }
                }
            }
        }
        .sheet(isPresented: $showCompare) {
            Compare()
        }
    }
}

// MARK: - Aircraft Card

// Individual card shown in the hangar grid — emoji thumbnail above name, manufacturer, and engine type badge
struct AircraftCard: View {
    let plane: Aircraft
    let emoji: String

    @ScaledMetric(relativeTo: .largeTitle) private var emojiSize: CGFloat = 52

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(
                    colors: [AeroTheme.bgDark.opacity(0.8), AeroTheme.bgMedium],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Text(emoji)
                    .font(.system(size: emojiSize))
                    .shadow(color: AeroTheme.shadowColor, radius: 8, y: 4)
            }
            .frame(height: 140)

            VStack(alignment: .leading, spacing: 7) {
                Text(plane.name)
                    .font(.callout.weight(.bold))
                    .foregroundStyle(AeroTheme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(plane.manufacturer)
                    .font(.footnote)
                    .foregroundStyle(AeroTheme.textSecondary)

                // Small coloured dot + engine type badge
                HStack(spacing: 4) {
                    Circle()
                        .fill(AeroTheme.skyBlue)
                        .frame(width: 6, height: 6)

                    Text(plane.engineType.uppercased())
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AeroTheme.skyBlue)
                }
                .padding(.top, 2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AeroTheme.glass)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(AeroTheme.glassBorder, lineWidth: 1)
        )
        .shadow(color: AeroTheme.shadowColor, radius: 12, y: 6)
    }
}

// MARK: - Sky Background

// Decorative deep-navy background with soft radial glow blobs for the hangar atmosphere
struct SkyBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AeroTheme.bgDark, AeroTheme.bgMedium],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Top-left indigo glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AeroTheme.accentIndigo.opacity(0.2),
                            AeroTheme.skyBlue.opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .blur(radius: 160)
                .offset(x: -180, y: -180)

            // Top-right sky blue glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AeroTheme.skyBlue.opacity(0.15),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 180
                    )
                )
                .frame(width: 350, height: 350)
                .blur(radius: 200)
                .offset(x: 200, y: -120)
        }
    }
}

#Preview {
    Hangar()
        .preferredColorScheme(.dark)
}
