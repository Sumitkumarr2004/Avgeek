import SwiftUI

// MARK: - Glass Card Modifier

// Applies a frosted-glass background with a subtle gradient fill and border stroke
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content.background(
            ZStack {
                // Gradient fill gives depth — lighter at top-left, darker at bottom-right
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [
                                AeroTheme.bgGlassTop.opacity(0.5),
                                AeroTheme.bgGlassBottom.opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                // Thin border to reinforce the glass edge
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                AeroTheme.accentIndigo.opacity(0.3),
                                AeroTheme.deepIndigo.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: Color.black.opacity(0.45), radius: 8, y: 4)
        )
    }
}

// Convenience modifier so views can call .glassCard() instead of .modifier(GlassCardModifier())
extension View {
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        self.modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
}
