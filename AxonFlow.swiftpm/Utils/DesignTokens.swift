import SwiftUI

// MARK: - Color Palette

/// Centralized design tokens for consistent theming across the app.
enum AppColor {
    // Primary neuron colors
    static let neuronBlue = Color(red: 0.3, green: 0.5, blue: 1.0)
    static let neuronCyan = Color(red: 0.3, green: 0.8, blue: 1.0)
    static let neuronFiring = Color(red: 0.3, green: 0.95, blue: 1.0)
    static let glowCyan = Color(red: 0.4, green: 1.0, blue: 1.0)
    
    // Synapse colors
    static let excitatory = Color(red: 0.4, green: 0.7, blue: 1.0)
    static let inhibitory = Color(red: 1.0, green: 0.3, blue: 0.3)
    
    // Accent colors
    static let accentPurple = Color(red: 0.6, green: 0.4, blue: 1.0)
    static let deepPurple = Color(red: 0.5, green: 0.3, blue: 0.9)
    static let accentGreen = Color(red: 0.3, green: 0.9, blue: 0.6)
    static let accentTeal = Color(red: 0.4, green: 0.8, blue: 0.9)
    static let accentOrange = Color(red: 1.0, green: 0.7, blue: 0.2)
    
    // Gold / Trophy
    static let gold = Color(red: 1.0, green: 0.8, blue: 0.2)
    static let goldDark = Color(red: 1.0, green: 0.6, blue: 0.2)
    static let goldBright = Color(red: 1.0, green: 0.85, blue: 0.3)
    
    // Destructive
    static let destructive = Color(red: 1.0, green: 0.4, blue: 0.4)
    static let destructiveBright = Color(red: 1.0, green: 0.3, blue: 0.3)
    
    // Backgrounds
    static let bgDeep = Color(red: 0.02, green: 0.02, blue: 0.08)
    static let bgPurple = Color(red: 0.05, green: 0.02, blue: 0.15)
    static let bgMid = Color(red: 0.03, green: 0.01, blue: 0.12)
    
    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.75)
    static let textTertiary = Color.white.opacity(0.6)
    static let textQuaternary = Color.white.opacity(0.4)
    
    // Gradients
    static let primaryGradient = LinearGradient(
        colors: [neuronBlue, deepPurple],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let titleGradient = LinearGradient(
        colors: [.white, Color(red: 0.7, green: 0.85, blue: 1.0)],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let subtitleGradient = LinearGradient(
        colors: [neuronCyan, deepPurple],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let backgroundGradient = LinearGradient(
        colors: [bgDeep, bgPurple, bgMid],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sheetGradient = LinearGradient(
        colors: [bgDeep, bgPurple],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let glassBorder = LinearGradient(
        colors: [Color.white.opacity(0.2), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Typography

/// Consistent SF Rounded typography scale
enum AppFont {
    static func largeTitle(_ size: CGFloat = 42) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func title(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func callout(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func caption(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func micro(_ size: CGFloat = 10) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func mono(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }
}

// MARK: - Spacing & Radius

enum AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
}

enum AppRadius {
    static let small: CGFloat = 12
    static let medium: CGFloat = 16
    static let large: CGFloat = 20
    static let xLarge: CGFloat = 24
}

// MARK: - Reusable View Modifiers

/// Glass-morphism card typically used for overlays, panels, and banners
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat
    var borderColor: Color
    var borderOpacity: Double
    
    init(
        cornerRadius: CGFloat = AppRadius.medium,
        borderColor: Color = .white,
        borderOpacity: Double = 0.15
    ) {
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.borderOpacity = borderOpacity
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                borderColor.opacity(borderOpacity),
                                lineWidth: 1
                            )
                    )
            )
    }
}

/// Capsule-shaped glass pill for status messages and banners
struct GlassCapsuleModifier: ViewModifier {
    var tintColor: Color
    var tintOpacity: Double
    
    init(tintColor: Color = .white, tintOpacity: Double = 0.0) {
        self.tintColor = tintColor
        self.tintOpacity = tintOpacity
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                Capsule()
                    .fill(tintColor.opacity(tintOpacity > 0 ? tintOpacity : 0.001))
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                    )
                    .clipShape(Capsule())
            )
    }
}

/// Bouncy button press effect
struct BounceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - View Extensions

extension View {
    /// Apply standard glass-morphism card background
    func glassCard(
        cornerRadius: CGFloat = AppRadius.medium,
        borderColor: Color = .white,
        borderOpacity: Double = 0.15
    ) -> some View {
        modifier(GlassCardModifier(
            cornerRadius: cornerRadius,
            borderColor: borderColor,
            borderOpacity: borderOpacity
        ))
    }
    
    /// Apply glass capsule background
    func glassCapsule(tintColor: Color = .white, tintOpacity: Double = 0.0) -> some View {
        modifier(GlassCapsuleModifier(tintColor: tintColor, tintOpacity: tintOpacity))
    }
}
