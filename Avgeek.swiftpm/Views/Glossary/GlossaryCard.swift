import SwiftUI

// MARK: - Glossary Card

// Expandable card showing an abbreviation — tap to reveal the full description
struct GlossaryCard: View {
    let code: GlossaryEntry
    @State private var isExpanded = false

    private let badgeColor = AeroTheme.deepIndigo

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 12) {
                    Text(code.shortForm)
                        .font(.caption.weight(.heavy))
                        .monospaced()
                        .foregroundStyle(.white)
                        .frame(minWidth: 64, alignment: .center)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        colors: [badgeColor, badgeColor.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: badgeColor.opacity(0.35), radius: 6, x: 0, y: 3)
                        )

                    Text(code.longForm)
                        .font(.subheadline)
                        .foregroundStyle(AeroTheme.textPrimary)
                        .lineLimit(isExpanded ? nil : 1)

                    Spacer(minLength: 4)

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AeroTheme.textSecondary.opacity(0.6))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }

                if isExpanded {
                    VStack(alignment: .leading, spacing: 8) {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [badgeColor.opacity(0.3), badgeColor.opacity(0.0)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(height: 0.8)

                        Text(code.description)
                            .font(.footnote)
                            .foregroundStyle(AeroTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineSpacing(3)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                AeroTheme.bgMedium.opacity(0.6),
                                AeroTheme.bgDark.opacity(0.8)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                RoundedRectangle(cornerRadius: 16)
                    .fill(AeroTheme.glass)
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AeroTheme.glassBorder, lineWidth: 1)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: AeroTheme.shadowColor.opacity(0.3), radius: 8, x: 0, y: 4)
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .onTapGesture {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(code.shortForm): \(code.longForm). \(isExpanded ? code.description : "Double-tap to expand definition.")")
        .accessibilityHint(isExpanded ? "Double-tap to collapse" : "Double-tap to expand definition")
        .accessibilityAddTraits(.isButton)
    }
}
