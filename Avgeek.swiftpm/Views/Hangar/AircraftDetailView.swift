import SwiftUI

// MARK: - Aircraft Detail View

// Full specification page for a single aircraft, including animated hero header, stats, and AI chat button
struct AircraftDetailView: View {
    let aircraft: Aircraft
    @Environment(\.dismiss) var dismiss
    @State private var appeared      = false
    @State private var spinning      = false
    @State private var showAIChat    = false

    @ScaledMetric(relativeTo: .title3) private var fanSizeLarge: CGFloat = 54
    @ScaledMetric(relativeTo: .body)   private var fanSizeSmall: CGFloat = 44

    var body: some View {
        ZStack(alignment: .top) {
            AeroTheme.bgDark.ignoresSafeArea()

            RadialGradient(
                colors: [AeroTheme.accentIndigo.opacity(0.30), AeroTheme.deepViolet.opacity(0.10), .clear],
                center: .top, startRadius: 0, endRadius: 480
            )
            .ignoresSafeArea().frame(height: 480).allowsHitTesting(false)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    heroHeader.padding(.top, 20)
                    keyStatsTrio.padding(.top, 26).padding(.horizontal, 18)
                    missionCard.padding(.top, 22).padding(.horizontal, 18)
                    engineFanCard.padding(.top, 22).padding(.horizontal, 18)
                    performanceSection.padding(.top, 22).padding(.horizontal, 18)
                    dimensionsSection.padding(.top, 22).padding(.horizontal, 18)
                    weightSection.padding(.top, 22).padding(.horizontal, 18)
                    historyCard.padding(.top, 22).padding(.horizontal, 18)
                    Spacer(minLength: 100)
                }
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                            showAIChat = true
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(AeroTheme.accentIndigo.opacity(0.35))
                                .frame(width: 68, height: 68)
                                .blur(radius: 14)
                                .accessibilityHidden(true)

                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [AeroTheme.accentIndigo, AeroTheme.deepViolet],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 56, height: 56)
                                .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 1))
                                .shadow(color: AeroTheme.accentIndigo.opacity(0.55), radius: 12, x: 0, y: 6)

                            Image(systemName: "questionmark.message.fill")
                                .font(.title2.weight(.semibold))
                                .foregroundStyle(.white)
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Ask AI about \(aircraft.name)")
                    .accessibilityHint("Opens an AI chat assistant for this aircraft")
                    .padding(.trailing, 22)
                    .padding(.bottom, 28)
                    .overlay(
                        Circle()
                            .stroke(AeroTheme.accentIndigo.opacity(appeared ? 0 : 0.6), lineWidth: 2)
                            .frame(width: 56, height: 56)
                            .scaleEffect(appeared ? 1.55 : 1.0)
                            .animation(
                                .easeOut(duration: 1.4)
                                    .repeatForever(autoreverses: false)
                                    .delay(0.8),
                                value: appeared
                            )
                            .padding(.trailing, 22)
                            .padding(.bottom, 28)
                    )
                }
            }

            if showAIChat {
                aiChatOverlay
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.65)) { appeared = true }
            spinning = true
        }
    }

    // MARK: AI Chat Overlay

    // Semi-transparent overlay that slides up from the bottom to show the AI chat panel
    var aiChatOverlay: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.40, dampingFraction: 0.78)) {
                        showAIChat = false
                    }
                }

            AircraftAIChat(aircraft: aircraft, onDismiss: {
                withAnimation(.spring(response: 0.40, dampingFraction: 0.78)) {
                    showAIChat = false
                }
            })
            .padding(.horizontal, 18)
            .padding(.top, 120)
            .padding(.bottom, 120)
        }
    }

    // MARK: Hero Header

    // Animated circular icon with aircraft name and manufacturer badge — fades in on appear
    var heroHeader: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle().fill(AeroTheme.accentIndigo.opacity(0.20)).frame(width: 170, height: 170).blur(radius: 38)
                Circle().stroke(AeroTheme.accentIndigo.opacity(0.10), lineWidth: 24).frame(width: 126, height: 126)
                Circle().stroke(
                    LinearGradient(colors: [AeroTheme.accentIndigo.opacity(0.90), AeroTheme.deepViolet.opacity(0.20)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5
                ).frame(width: 112, height: 112)
                Circle().fill(LinearGradient(colors: [AeroTheme.bgMedium, AeroTheme.bgDark],
                                             startPoint: .top, endPoint: .bottom)).frame(width: 108, height: 108)
                Image(systemName: iconFor(aircraft.engineType))
                    .font(.largeTitle.weight(.medium))
                    .foregroundStyle(LinearGradient(colors: [.white, AeroTheme.accentIndigo.opacity(0.70)],
                                                    startPoint: .top, endPoint: .bottom))
                    .scaleEffect(appeared ? 1 : 0.30).opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 0.56, dampingFraction: 0.60), value: appeared)
            }
            VStack(spacing: 10) {
                Text(aircraft.name)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(.white).multilineTextAlignment(.center)
                    .lineLimit(2).minimumScaleFactor(0.7)
                    .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 16)
                    .animation(.easeOut(duration: 0.45).delay(0.10), value: appeared)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 8) {
                    Text(aircraft.manufacturer.uppercased())
                        .font(.caption.weight(.bold)).tracking(2.0).foregroundStyle(AeroTheme.textSecondary)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Capsule().fill(AeroTheme.bgMedium)
                            .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1)))
                    Text(aircraft.engineType.uppercased())
                        .font(.caption2.weight(.heavy)).tracking(1.5).foregroundStyle(AeroTheme.accentIndigo)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(AeroTheme.accentIndigo.opacity(0.14))
                            .overlay(Capsule().stroke(AeroTheme.accentIndigo.opacity(0.40), lineWidth: 1)))
                }
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.45).delay(0.17), value: appeared)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Manufacturer: \(aircraft.manufacturer). Engine type: \(aircraft.engineType).")
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Key Stats

    // Three headline figures shown below the hero: seats, range, max speed
    var keyStatsTrio: some View {
        HStack(spacing: 10) {
            DetailStatPill(value: aircraft.passengerCapacity, label: "Seats",     icon: "person.2.fill",       delay: 0.08)
            DetailStatPill(value: rangeClean(aircraft.range), label: "Range",     icon: "globe.americas.fill", delay: 0.16)
            DetailStatPill(value: speedClean(aircraft.maxSpeed), label: "Max Speed", icon: "speedometer",      delay: 0.24)
        }
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.20), value: appeared)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Key stats: \(aircraft.passengerCapacity) seats. Range \(rangeClean(aircraft.range)). Max speed \(speedClean(aircraft.maxSpeed)).")
    }

    // MARK: Mission Profile Card

    // Aircraft description plus a dynamically chosen fun fact
    var missionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardHeader("Mission Profile", icon: "map.fill")
            Text(aircraft.description).font(.subheadline).lineSpacing(6).foregroundStyle(AeroTheme.textSecondary)
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill").font(.caption).foregroundStyle(AeroTheme.accentIndigo)
                    .accessibilityHidden(true)
                Text(funFact).font(.caption).foregroundStyle(AeroTheme.textSecondary).lineLimit(2)
            }
            .padding(.horizontal, 12).padding(.vertical, 10).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12).fill(AeroTheme.accentIndigo.opacity(0.14))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AeroTheme.accentIndigo.opacity(0.22), lineWidth: 1)))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Fun fact: \(funFact)")
        }
        .padding(18).indigoCard()
        .accessibilityElement(children: .contain)
    }

    // MARK: Propulsion Card

    // Animated spinning fan icons with engine model, thrust, and fuel capacity details
    var engineFanCard: some View {
        VStack(spacing: 18) {
            HStack(spacing: 10) {
                cardHeader("Propulsion", icon: "fanblades.fill")
                Spacer()
                Text("\(aircraft.engineCount) ENGINE\(aircraft.engineCount > 1 ? "S" : "")")
                    .font(.caption.weight(.heavy)).tracking(1.5).foregroundStyle(AeroTheme.accentIndigo)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Capsule().fill(AeroTheme.accentIndigo.opacity(0.14))
                        .overlay(Capsule().stroke(AeroTheme.accentIndigo.opacity(0.35), lineWidth: 1)))
            }
            HStack(alignment: .top, spacing: 18) {
                fanGrid
                Rectangle().fill(Color.white.opacity(0.07)).frame(width: 1).padding(.vertical, 4)
                VStack(alignment: .leading, spacing: 10) {
                    engineDetailRow(icon: "gearshape.2.fill", label: "Model",   value: aircraft.engineModel)
                    engineDetailRow(icon: "flame.fill",        label: "Thrust",  value: aircraft.thrustPerEngine)
                    engineDetailRow(icon: "fuelpump.fill",     label: "Fuel",    value: aircraft.fuelCapacity.formattedLitres)
                    engineDetailRow(icon: "cloud.fill",        label: "Ceiling", value: aircraft.serviceCeiling)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(18).indigoCard(borderAccent: true)
    }

    @ViewBuilder
    var fanGrid: some View {
        let count = min(aircraft.engineCount, 4)
        if count <= 3 {
            VStack(spacing: 6) {
                HStack(spacing: 10) {
                    ForEach(0..<count, id: \.self) { i in fanIcon(index: i) }
                }
                Text(count == 1 ? "Single" : "\(count)× Turbine")
                    .font(.caption2.weight(.bold)).foregroundStyle(AeroTheme.textTertiary).tracking(0.5)
            }
        } else {
            VStack(spacing: 8) {
                HStack(spacing: 8) { fanIcon(index: 0); fanIcon(index: 1) }
                HStack(spacing: 8) { fanIcon(index: 2); fanIcon(index: 3) }
                Text("4× Turbine")
                    .font(.caption2.weight(.bold)).foregroundStyle(AeroTheme.textTertiary).tracking(0.5)
            }
        }
    }

    func fanIcon(index: Int) -> some View {
        let count = min(aircraft.engineCount, 4)
        let size: CGFloat = count <= 3 ? fanSizeLarge : fanSizeSmall
        let fanFont: Font = count <= 3 ? .title3 : .body
        return ZStack {
            Circle().fill(AeroTheme.accentIndigo.opacity(0.10)).frame(width: size, height: size).blur(radius: 4)
            Circle().stroke(AeroTheme.accentIndigo.opacity(0.25), lineWidth: 1).frame(width: size - 4, height: size - 4)
            Circle().fill(LinearGradient(colors: [AeroTheme.bgMedium, AeroTheme.bgDark],
                                         startPoint: .top, endPoint: .bottom)).frame(width: size - 6, height: size - 6)
            Image(systemName: "fanblades.fill").font(fanFont)
                .foregroundStyle(LinearGradient(colors: [.white.opacity(0.95), AeroTheme.accentIndigo.opacity(0.60)],
                                                startPoint: .top, endPoint: .bottom))
                .rotationEffect(.degrees(spinning ? 360 : 0))
                .animation(.linear(duration: 1.5 - Double(index) * 0.05).repeatForever(autoreverses: false), value: spinning)
        }
    }

    func engineDetailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AeroTheme.accentIndigo)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.caption2.weight(.bold)).foregroundStyle(AeroTheme.textTertiary).textCase(.uppercase).tracking(0.4)
                Text(value).font(.caption.weight(.semibold)).foregroundStyle(.white).lineLimit(2).minimumScaleFactor(0.75)
            }
        }
    }

    // MARK: Performance Section

    var performanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardHeader("Performance", icon: "speedometer")
            VStack(spacing: 16) {
                DetailIndigoRow(label: "Max Speed",       value: aircraft.maxSpeed,       rank: "TOP")
                DetailIndigoRow(label: "Cruise Speed",    value: aircraft.cruiseSpeed,    rank: nil)
                DetailIndigoRow(label: "Range",           value: aircraft.range,          rank: nil)
                DetailIndigoRow(label: "Service Ceiling", value: aircraft.serviceCeiling, rank: nil)
                DetailIndigoRow(label: "Climb Rate",      value: aircraft.climbRate,      rank: nil)
            }
        }
        .padding(18).indigoCard()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Performance specifications")
    }

    // MARK: Dimensions Section

    // Visual diagram with length and wingspan annotations, plus tile summaries below
    var dimensionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardHeader("Dimensions", icon: "ruler.fill")

            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [AeroTheme.accentIndigo.opacity(0.14).opacity(0.6), AeroTheme.bgDark.opacity(0.4)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AeroTheme.accentIndigo.opacity(0.15), lineWidth: 1)
                    )

                HStack(spacing: 0) {
                    VStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AeroTheme.accentIndigo.opacity(0.5))
                        Rectangle().fill(AeroTheme.accentIndigo.opacity(0.25)).frame(width: 1)
                        Text(aircraft.length)
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(AeroTheme.accentIndigo)
                            .lineLimit(1).minimumScaleFactor(0.6)
                            .rotationEffect(.degrees(-90))
                            .fixedSize(horizontal: false, vertical: true)
                        Rectangle().fill(AeroTheme.accentIndigo.opacity(0.25)).frame(width: 1)
                        Image(systemName: "arrow.down")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AeroTheme.accentIndigo.opacity(0.5))
                    }
                    .frame(width: 36).padding(.vertical, 12)

                    VStack(spacing: 0) {
                        Spacer()
                        Image(systemName: "airplane")
                            .font(.largeTitle.weight(.ultraLight))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white.opacity(0.65), AeroTheme.accentIndigo.opacity(0.35)],
                                    startPoint: .top, endPoint: .bottom
                                )
                            )
                            .rotationEffect(.degrees(-90))
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.left")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(AeroTheme.accentIndigo.opacity(0.5))
                            Rectangle().fill(AeroTheme.accentIndigo.opacity(0.25)).frame(height: 1)
                            Text(aircraft.wingspan)
                                .font(.system(.caption, design: .monospaced).weight(.bold))
                                .foregroundStyle(AeroTheme.accentIndigo)
                                .lineLimit(1).minimumScaleFactor(0.6)
                            Rectangle().fill(AeroTheme.accentIndigo.opacity(0.25)).frame(height: 1)
                            Image(systemName: "arrow.right")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(AeroTheme.accentIndigo.opacity(0.5))
                        }
                        .padding(.top, 6)
                        Text("WINGSPAN")
                            .font(.caption2.weight(.heavy)).tracking(1.5)
                            .foregroundStyle(AeroTheme.textTertiary).padding(.top, 2)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AeroTheme.skyBlue.opacity(0.5))
                        Rectangle().fill(AeroTheme.skyBlue.opacity(0.25)).frame(width: 1)
                        Text(aircraft.height)
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(AeroTheme.skyBlue)
                            .lineLimit(1).minimumScaleFactor(0.6)
                            .rotationEffect(.degrees(90))
                            .fixedSize(horizontal: false, vertical: true)
                        Rectangle().fill(AeroTheme.skyBlue.opacity(0.25)).frame(width: 1)
                        Image(systemName: "arrow.down")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AeroTheme.skyBlue.opacity(0.5))
                    }
                    .frame(width: 36).padding(.vertical, 12)
                }
            }
            .frame(height: 180).clipped()

            HStack(spacing: 0) {
                Text("LENGTH")
                    .font(.caption2.weight(.heavy)).tracking(1.2)
                    .foregroundStyle(AeroTheme.textTertiary).frame(width: 40)
                Spacer()
                Text("HEIGHT")
                    .font(.caption2.weight(.heavy)).tracking(1.2)
                    .foregroundStyle(AeroTheme.textTertiary).frame(width: 36)
            }
            .padding(.top, -10)

            HStack(spacing: 10) {
                DetailDimensionTile(icon: "arrow.left.and.right", label: "LENGTH",    value: aircraft.length,   accent: AeroTheme.accentIndigo)
                DetailDimensionTile(icon: "arrow.up.and.down",    label: "HEIGHT",    value: aircraft.height,   accent: AeroTheme.skyBlue)
                DetailDimensionTile(icon: "square.dashed",        label: "WING AREA", value: aircraft.wingArea, accent: AeroTheme.deepViolet)
            }
        }
        .padding(18).indigoCard()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Dimensions: length \(aircraft.length), wingspan \(aircraft.wingspan), height \(aircraft.height), wing area \(aircraft.wingArea).")
    }

    // MARK: Weight & Payload Section

    var weightSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardHeader("Weight & Payload", icon: "scalemass.fill")
            VStack(spacing: 16) {
                DetailIndigoRow(label: "Max Takeoff", value: aircraft.maxTakeoffWeight, rank: "MAX")
                DetailIndigoRow(label: "Max Landing", value: aircraft.maxLandingWeight, rank: nil)
                DetailIndigoRow(label: "Empty",       value: aircraft.emptyWeight,      rank: nil)
                DetailIndigoRow(label: "Payload",     value: aircraft.maxPayload,       rank: nil)
            }
        }
        .padding(18).indigoCard()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Weight and payload specifications")
    }

    // MARK: History Card

    var historyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardHeader("Aircraft History", icon: "clock.fill")
            HStack(spacing: 0) {
                DetailHistoryCell(icon: "calendar",           label: "First Flight", value: aircraft.firstFlight)
                Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1, height: 48).accessibilityHidden(true)
                DetailHistoryCell(icon: "airplane.circle",    label: "Production",   value: aircraft.productionYears)
                Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1, height: 48).accessibilityHidden(true)
                DetailHistoryCell(icon: "number.square.fill", label: "Built",        value: aircraft.unitsProduced)
            }
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 14).fill(AeroTheme.accentIndigo.opacity(0.14)))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("First flight: \(aircraft.firstFlight). Production years: \(aircraft.productionYears). Units built: \(aircraft.unitsProduced).")
        }
        .padding(18).indigoCard()
    }

    func cardHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(AeroTheme.accentIndigo.opacity(0.14)).frame(width: 30, height: 30)
                Image(systemName: icon).font(.footnote.weight(.semibold)).foregroundStyle(AeroTheme.accentIndigo)
            }
            Text(title).font(.headline.weight(.bold)).foregroundStyle(.white)
        }
    }

    // Maps engine type string to an appropriate SF Symbol
    func iconFor(_ type: String) -> String {
        switch type {
        case "Military": return "staroflife.shield.fill"
        case "helicopter":     return "fanblades"
        case "Cargo":    return "shippingbox"
        default:         return "airplane"
        }
    }

    func speedClean(_ s: String) -> String { s.components(separatedBy: "(").first?.trimmingCharacters(in: .whitespaces) ?? s }
    func rangeClean(_ s: String) -> String { s.components(separatedBy: " ").prefix(2).joined(separator: " ") }

    // Picks a context-sensitive fun fact based on the aircraft's data
    var funFact: String {
        if aircraft.unitsProduced.contains("44,000") { return "The most-produced aircraft in history — over 44,000 built!" }
        if aircraft.maxSpeed.contains("Mach 2")      { return "Travels faster than a rifle bullet at Mach 2+!" }
        if aircraft.range.contains("14,")            { return "Its range can link almost any two cities on Earth non-stop." }
        if aircraft.engineCount >= 4                 { return "Four engines deliver extraordinary redundancy at altitude." }
        return "A landmark in modern aviation history."
    }
}

// MARK: - Indigo Card Style

extension View {
    // Reusable card background used on all detail sections
    func indigoCard(borderAccent: Bool = false) -> some View {
        self.background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AeroTheme.bgMedium.opacity(0.90))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(LinearGradient(
                            colors: borderAccent
                                ? [AeroTheme.accentIndigo.opacity(0.40), Color.white.opacity(0.06)]
                                : [Color.white.opacity(0.12), Color.white.opacity(0.03)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.38), radius: 18, x: 0, y: 8)
        )
    }
}

// MARK: - Supporting Views

// Small pill showing a single stat value with icon and label
private struct DetailStatPill: View {
    let value: String
    let label: String
    let icon: String
    let delay: Double
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(AeroTheme.accentIndigo.opacity(0.14)).frame(width: 46, height: 46)
                Circle().stroke(AeroTheme.accentIndigo.opacity(0.30), lineWidth: 1).frame(width: 46, height: 46)
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AeroTheme.accentIndigo)
            }
            Text(value)
                .font(.system(.footnote, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AeroTheme.textTertiary)
                .textCase(.uppercase).tracking(0.6)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 16).padding(.horizontal, 4)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AeroTheme.bgMedium)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(AeroTheme.accentIndigo.opacity(0.20), lineWidth: 1))
        )
        .scaleEffect(appeared ? 1 : 0.82).opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.68).delay(delay)) { appeared = true }
        }
    }
}

// A single labelled data row within a detail section card
private struct DetailIndigoRow: View {
    let label: String
    let value: String
    let rank: String?

    var body: some View {
        HStack(spacing: 6) {
            Text(label).font(.subheadline.weight(.medium)).foregroundStyle(AeroTheme.textSecondary)
            if let r = rank {
                Text(r)
                    .font(.caption2.weight(.heavy)).tracking(1)
                    .foregroundStyle(AeroTheme.accentIndigo)
                    .padding(.horizontal, 5).padding(.vertical, 2)
                    .background(Capsule().fill(AeroTheme.accentIndigo.opacity(0.14)))
            }
            Spacer()
            Text(value)
                .font(.subheadline.weight(.bold)).foregroundStyle(.white)
                .lineLimit(1).minimumScaleFactor(0.65)
        }
        .padding(.vertical, 4)
    }
}

// One of three equally-spaced cells in the history card footer
private struct DetailHistoryCell: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon).font(.subheadline).foregroundStyle(AeroTheme.accentIndigo)
            Text(value)
                .font(.caption.weight(.bold)).foregroundStyle(.white)
                .multilineTextAlignment(.center).lineLimit(2)
            Text(label)
                .font(.caption2.weight(.semibold)).foregroundStyle(AeroTheme.textTertiary)
                .textCase(.uppercase).tracking(0.4)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
    }
}

// Small tile summarising one dimension (length, height, wing area)
private struct DetailDimensionTile: View {
    let icon: String
    let label: String
    let value: String
    var accent: Color = AeroTheme.accentIndigo

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle().fill(accent.opacity(0.12)).frame(width: 34, height: 34)
                Image(systemName: icon).font(.subheadline.weight(.semibold)).foregroundStyle(accent)
            }
            Text(value)
                .font(.system(.footnote, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(2).minimumScaleFactor(0.65).multilineTextAlignment(.center)
            Text(label)
                .font(.caption2.weight(.heavy))
                .tracking(1).foregroundStyle(AeroTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14).padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.04))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(accent.opacity(0.12), lineWidth: 1))
        )
    }
}

#Preview {
    AircraftDetailView(aircraft: fleet[2])
}
