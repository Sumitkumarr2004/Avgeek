import SwiftUI

// MARK: - Discover View

// Home screen showing the main feature cards — adapts layout for iPad vs iPhone
struct DiscoverView: View {
    @Environment(\.horizontalSizeClass) var hSize
    @AppStorage("totalAircraftSpotted") private var totalSpotted = 0
    @State private var showSpottedLog = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [AeroTheme.bgPage, AeroTheme.bgPageDeep],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // iPad gets a side-by-side layout; iPhone stacks everything vertically
                if hSize == .regular {
                    HStack(spacing: 32) {
                        headerSection.frame(maxWidth: 340)
                        Spacer()
                        ScrollView(showsIndicators: false) {
                            cardGrid
                        }
                    }
                    .padding()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 24) {
                            headerSection.padding(.top, 20)
                            cardGrid
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
        }
        .sheet(isPresented: $showSpottedLog) {
            SpottedLogView()
        }
    }

    // MARK: Header

    // App title and tagline at the top of the screen
    var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Spacer().frame(height: 20)
            HStack(spacing: 8) {
                Text("Avgeek")
                    .font(.largeTitle.bold())
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AeroTheme.textPrimary, AeroTheme.skyBlue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .accessibilityAddTraits(.isHeader)
            }

            Text("AI-Powered Aviation Learning")
                .font(.subheadline)
                .foregroundStyle(AeroTheme.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Avgeek. AI-Powered Aviation Learning.")
    }

    // MARK: Card Grid

    // The three main feature cards stacked vertically
    var cardGrid: some View {
        VStack(spacing: 20) {
            identifyAircraftCard

            NavigationLink(destination: FlightVisualizerView()) {
                flightVisualizerCard
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("Flight Visualizer. Explore real-time simulation.")

            NavigationLink(destination: Hangar()) {
                hangarCard
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("Hangar. Browse the aircraft collection.")
        }
        .padding(.bottom, 20)
    }

    // MARK: Identify Aircraft Card

    // Camera recognition card — also shows the total spotted count and links to the log
    var identifyAircraftCard: some View {
        VStack(spacing: 0) {
            NavigationLink(destination: IdentifyAircraftView()) {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AeroTheme.accentIndigo.opacity(0.3), AeroTheme.deepViolet.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)

                        Image(systemName: "camera.viewfinder")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AeroTheme.accentIndigo, AeroTheme.deepViolet],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .accessibilityHidden(true)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Identify Aircraft")
                            .font(.title2.bold())
                            .foregroundStyle(AeroTheme.textPrimary)

                        Text("AI Recognition")
                            .font(.subheadline)
                            .foregroundStyle(AeroTheme.textSecondary)
                    }

                    Spacer()
                }
                .padding(24)
                .background(
                    LinearGradient(
                        colors: [
                            AeroTheme.accentIndigo.opacity(0.15),
                            AeroTheme.deepViolet.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("Identify Aircraft. Use AI to recognise aircraft from your camera.")

            Rectangle()
                .fill(AeroTheme.accentIndigo.opacity(0.15))
                .frame(height: 1)

            // Tapping here opens the full spotted history sheet
            Button {
                showSpottedLog = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "binoculars.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AeroTheme.skyBlue)
                        .accessibilityHidden(true)

                    Text("\(totalSpotted) Aircraft Spotted")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AeroTheme.textSecondary)

                    Spacer()

                    Text("View Log")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AeroTheme.accentIndigo)

                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AeroTheme.accentIndigo.opacity(0.6))
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [
                            AeroTheme.accentIndigo.opacity(0.08),
                            AeroTheme.deepViolet.opacity(0.05)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel("\(totalSpotted) aircraft spotted. Tap to view your spotted log.")

            // Coloured accent bar at the bottom of the card
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [AeroTheme.accentIndigo, AeroTheme.deepViolet],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 6)
        }
        .glassCard(cornerRadius: 20)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [AeroTheme.accentIndigo.opacity(0.5), AeroTheme.deepViolet.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
    }

    // MARK: Flight Visualizer Card

    var flightVisualizerCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AeroTheme.skyBlue.opacity(0.3), AeroTheme.accentIndigo.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)

                    Image(systemName: "airplane.departure")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AeroTheme.skyBlue, AeroTheme.accentIndigo],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Flight Visualizer")
                        .font(.title2.bold())
                        .foregroundStyle(AeroTheme.textPrimary)

                    Text("Real-time flight simulation.")
                        .font(.subheadline)
                        .foregroundStyle(AeroTheme.textSecondary)
                }

                Spacer()
            }
            .padding(24)
            .background(
                LinearGradient(
                    colors: [
                        AeroTheme.skyBlue.opacity(0.15),
                        AeroTheme.accentIndigo.opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [AeroTheme.skyBlue, AeroTheme.accentIndigo],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 6)
        }
        .glassCard(cornerRadius: 20)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [AeroTheme.skyBlue.opacity(0.5), AeroTheme.accentIndigo.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
    }

    // MARK: Hangar Card

    var hangarCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AeroTheme.accentIndigo.opacity(0.3), AeroTheme.deepIndigo.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)

                    Image(systemName: "building.2.fill")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AeroTheme.accentIndigo, AeroTheme.deepIndigo],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Hangar")
                        .font(.title2.bold())
                        .foregroundStyle(AeroTheme.textPrimary)

                    Text("Aircraft Collection")
                        .font(.subheadline)
                        .foregroundStyle(AeroTheme.textSecondary)
                }

                Spacer()
            }
            .padding(24)
            .background(
                LinearGradient(
                    colors: [
                        AeroTheme.accentIndigo.opacity(0.15),
                        AeroTheme.deepIndigo.opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [AeroTheme.accentIndigo, AeroTheme.deepIndigo],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 6)
        }
        .glassCard(cornerRadius: 20)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [AeroTheme.accentIndigo.opacity(0.5), AeroTheme.deepIndigo.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
    }
}

#Preview {
    DiscoverView()
        .preferredColorScheme(.dark)
}
