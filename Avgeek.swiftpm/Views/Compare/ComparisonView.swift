import SwiftUI

// MARK: - Comparison View

// Side-by-side spec comparison of two aircraft, organised into grouped sections
struct ComparisonView: View {
    let aircraft1: Aircraft
    let aircraft2: Aircraft

    var body: some View {
        VStack(spacing: 0) {

            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    VStack(spacing: 3) {
                        Text(aircraft1.name)
                            .font(.subheadline.bold())
                            .foregroundStyle(AeroTheme.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text(aircraft1.manufacturer)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AeroTheme.accentIndigo)
                    }
                    .frame(maxWidth: .infinity)

                    ZStack {
                        Circle()
                            .fill(AeroTheme.glass)
                            .frame(width: 32, height: 32)
                            .overlay(Circle().stroke(AeroTheme.glassBorder, lineWidth: 1))
                        Text("VS")
                            .font(.caption2.weight(.heavy).monospaced())
                            .foregroundStyle(AeroTheme.skyBlue)
                    }

                    VStack(spacing: 3) {
                        Text(aircraft2.name)
                            .font(.subheadline.bold())
                            .foregroundStyle(AeroTheme.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text(aircraft2.manufacturer)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AeroTheme.skyBlue)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.clear, AeroTheme.accentIndigo.opacity(0.3), Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    ComparisonSection(title: "Performance", icon: "speedometer") {
                        ComparisonRow(title: "Max Speed", value1: aircraft1.maxSpeed, value2: aircraft2.maxSpeed)
                        ComparisonRow(title: "Cruise Speed", value1: aircraft1.cruiseSpeed, value2: aircraft2.cruiseSpeed)
                        ComparisonRow(title: "Range", value1: aircraft1.range, value2: aircraft2.range)
                        ComparisonRow(title: "Service Ceiling", value1: aircraft1.serviceCeiling, value2: aircraft2.serviceCeiling)
                        ComparisonRow(title: "Climb Rate", value1: aircraft1.climbRate, value2: aircraft2.climbRate)
                        ComparisonRow(title: "Cruise Altitude", value1: aircraft1.cruiseAltitude, value2: aircraft2.cruiseAltitude)
                    }

                    ComparisonSection(title: "Capacity", icon: "person.2.fill") {
                        ComparisonRow(title: "Passengers", value1: aircraft1.passengerCapacity, value2: aircraft2.passengerCapacity)
                        ComparisonRow(title: "Fuel Capacity", value1: aircraft1.fuelCapacity.formattedLitres, value2: aircraft2.fuelCapacity.formattedLitres)
                        ComparisonRow(title: "Cargo Volume", value1: aircraft1.cargoVolume, value2: aircraft2.cargoVolume)
                    }

                    ComparisonSection(title: "Weight", icon: "scalemass.fill") {
                        ComparisonRow(title: "Max Takeoff", value1: aircraft1.maxTakeoffWeight, value2: aircraft2.maxTakeoffWeight)
                        ComparisonRow(title: "Max Landing", value1: aircraft1.maxLandingWeight, value2: aircraft2.maxLandingWeight)
                        ComparisonRow(title: "Max Payload", value1: aircraft1.maxPayload, value2: aircraft2.maxPayload)
                    }

                    ComparisonSection(title: "Dimensions", icon: "ruler.fill") {
                        ComparisonRow(title: "Length", value1: aircraft1.length, value2: aircraft2.length)
                        ComparisonRow(title: "Wingspan", value1: aircraft1.wingspan, value2: aircraft2.wingspan)
                        ComparisonRow(title: "Height", value1: aircraft1.height, value2: aircraft2.height)
                        ComparisonRow(title: "Wing Area", value1: aircraft1.wingArea, value2: aircraft2.wingArea)
                    }

                    ComparisonSection(title: "Powerplant", icon: "engine.combustion.fill") {
                        ComparisonRow(title: "Engine Type", value1: aircraft1.engineType, value2: aircraft2.engineType)
                        ComparisonRow(title: "Engine Model", value1: aircraft1.engineModel, value2: aircraft2.engineModel)
                        ComparisonRow(title: "Engine Count", value1: "\(aircraft1.engineCount)", value2: "\(aircraft2.engineCount)")
                        ComparisonRow(title: "Thrust / Engine", value1: aircraft1.thrustPerEngine, value2: aircraft2.thrustPerEngine)
                    }

                    ComparisonSection(title: "History", icon: "calendar") {
                        ComparisonRow(title: "First Flight", value1: aircraft1.firstFlight, value2: aircraft2.firstFlight)
                        ComparisonRow(title: "Production", value1: aircraft1.productionYears, value2: aircraft2.productionYears)
                        ComparisonRow(title: "Units Built", value1: aircraft1.unitsProduced, value2: aircraft2.unitsProduced)
                    }

                    VStack(spacing: 12) {
                        DescriptionCard(title: aircraft1.name, description: aircraft1.description)
                        DescriptionCard(title: aircraft2.name, description: aircraft2.description)
                    }
                    .padding(.top, 8)

                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
        }
    }
}

// MARK: - Comparison Section

// A labelled group of ComparisonRows with a glass card background
struct ComparisonSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.footnote.bold())
                    .foregroundStyle(AeroTheme.skyBlue)
                Text(title.uppercased())
                    .font(.caption.weight(.bold).monospaced())
                    .foregroundStyle(AeroTheme.skyBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            VStack(spacing: 0) {
                content
            }
            .padding(.bottom, 6)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [AeroTheme.bgMedium.opacity(0.5), AeroTheme.bgDark.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(AeroTheme.glass)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AeroTheme.glassBorder, lineWidth: 1)
                )
        )
    }
}

// MARK: - Comparison Row

// One data field shown side by side for both aircraft with a central divider
struct ComparisonRow: View {
    let title: String
    let value1: String
    let value2: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(AeroTheme.textSecondary.opacity(0.7))

            HStack(spacing: 0) {
                Text(value1)
                    .font(.footnote.bold())
                    .foregroundStyle(AeroTheme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)

                Rectangle()
                    .fill(AeroTheme.textSecondary.opacity(0.15))
                    .frame(width: 1, height: 20)

                Text(value2)
                    .font(.footnote.bold())
                    .foregroundStyle(AeroTheme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: - Description Card

// Aircraft description text block shown at the bottom of the comparison
struct DescriptionCard: View {
    let title: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(AeroTheme.textPrimary)

            Text(description)
                .font(.footnote)
                .foregroundStyle(AeroTheme.textSecondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AeroTheme.glass)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AeroTheme.glassBorder, lineWidth: 1)
                )
        )
    }
}
