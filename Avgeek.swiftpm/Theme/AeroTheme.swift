import Foundation
import SwiftUI

// MARK: - AeroTheme

// Centralised design tokens for the app — all colours and gradients live here
struct AeroTheme {

    // MARK: Backgrounds

    static let bgDark        = Color(red: 5/255,  green: 5/255,  blue: 15/255)
    static let bgMedium      = Color(red: 18/255, green: 20/255, blue: 40/255)
    static let bgPage        = Color(red: 0.02,   green: 0.02,   blue: 0.08)
    static let bgPageDeep    = Color(red: 0.01,   green: 0.01,   blue: 0.05)
    static let bgSurface     = Color(red: 0.04,   green: 0.04,   blue: 0.16)
    static let bgSurfaceMid  = Color(red: 0.06,   green: 0.06,   blue: 0.16)
    static let bgSheet       = Color(red: 0.01,   green: 0.01,   blue: 0.06)
    // Glass card fill colours — top is slightly lighter for a layered look
    static let bgGlassTop    = Color(red: 0.08,   green: 0.08,   blue: 0.18)
    static let bgGlassBottom = Color(red: 0.04,   green: 0.04,   blue: 0.12)

    // MARK: Accent Colours

    static let skyBlue      = Color(red: 50/255,  green: 180/255, blue: 255/255)
    static let accentIndigo = Color(red: 88/255,  green: 85/255,  blue: 255/255)
    static let deepIndigo   = Color(red: 45/255,  green: 40/255,  blue: 140/255)
    static let deepViolet   = Color(red: 120/255, green: 50/255,  blue: 200/255)

    // MARK: Gradients

    static let skyGradient = LinearGradient(
        colors: [Color(red: 0, green: 200/255, blue: 255/255), accentIndigo],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Used for sheet backgrounds and darker overlays
    static let duskGradient = LinearGradient(
        colors: [deepIndigo.opacity(0.8), deepViolet.opacity(0.6)],
        startPoint: .top,
        endPoint: .bottom
    )

    // Main CTA gradient used on buttons and category chips
    static let premiumGradient = LinearGradient(
        colors: [accentIndigo, deepViolet],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Text

    static let textPrimary     = Color.white
    static let textSecondary   = Color(red: 180/255, green: 190/255, blue: 220/255)
    static let textTertiary    = Color.white.opacity(0.4)
    static let textPlaceholder = Color(white: 0.55)

    // MARK: Glass / Surface

    // Subtle semi-transparent fills used on glass card backgrounds
    static let glass       = Color.white.opacity(0.06)
    static let glassStrong = Color(red: 30/255, green: 35/255, blue: 60/255).opacity(0.4)
    static let glassBorder = LinearGradient(
        colors: [Color.white.opacity(0.2), Color.white.opacity(0.02)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Shadows & Glow

    static let shadowColor = Color.black.opacity(0.5)
    static let glowColor   = accentIndigo.opacity(0.6)

    // MARK: Status Colours

    static let statusWarning = Color(red: 1.0,  green: 0.58, blue: 0.0)
    static let statusCaution = Color(red: 1.0,  green: 0.80, blue: 0.0)
    static let statusError   = Color(red: 0.90, green: 0.18, blue: 0.18)
    static let statusSuccess = Color(red: 0.18, green: 0.78, blue: 0.36)
    static let statusFuel    = Color(red: 0.0,  green: 0.86, blue: 1.0)

    // MARK: Overlays

    static let overlayDim   = Color.black.opacity(0.45)
    static let overlayHUD   = Color.black.opacity(0.70)
    static let overlayLight = Color.black.opacity(0.35)
}
