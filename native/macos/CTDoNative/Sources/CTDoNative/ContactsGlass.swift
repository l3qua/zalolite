import SwiftUI

/// A rectangle whose top and/or bottom corners are rounded, so the rows of one list section
/// read as a single glass platter while the list itself stays lazy. (`UnevenRoundedRectangle`
/// needs macOS 14, and the legacy build targets macOS 13.)
struct PlatterSlice: Shape {
    var top: Bool
    var bottom: Bool
    var radius: CGFloat = 20
    func path(in rect: CGRect) -> Path {
        let t = top ? min(radius, rect.height / 2) : 0, b = bottom ? min(radius, rect.height / 2) : 0
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + t))
        if t > 0 { path.addArc(center: CGPoint(x: rect.minX + t, y: rect.minY + t), radius: t, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false) }
        path.addLine(to: CGPoint(x: rect.maxX - t, y: rect.minY))
        if t > 0 { path.addArc(center: CGPoint(x: rect.maxX - t, y: rect.minY + t), radius: t, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false) }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - b))
        if b > 0 { path.addArc(center: CGPoint(x: rect.maxX - b, y: rect.maxY - b), radius: b, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false) }
        path.addLine(to: CGPoint(x: rect.minX + b, y: rect.maxY))
        if b > 0 { path.addArc(center: CGPoint(x: rect.minX + b, y: rect.maxY - b), radius: b, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false) }
        path.closeSubpath()
        return path
    }
}

/// Frosted platter behind list rows: a material with a light wash so names stay readable over
/// any wallpaper, and an opaque fill with Reduce Transparency.
struct PlatterBackground<S: Shape>: ViewModifier {
    let shape: S
    var hovered = false
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View {
        content.background {
            if reduceTransparency {
                shape.fill(Color(nsColor: .controlBackgroundColor))
            } else {
                shape.fill(.regularMaterial)
                    .overlay { shape.fill((scheme == .dark ? Color.black : Color.white).opacity(scheme == .dark ? 0.18 : 0.42)) }
            }
            if hovered { shape.fill(Color.primary.opacity(0.05)) }
        }
    }
}

/// Liquid Glass buttons on macOS 26; bordered buttons on older systems.
struct GlassButtonLook: ViewModifier {
    var prominent = false
    @ViewBuilder func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            if prominent { content.buttonStyle(.glassProminent) } else { content.buttonStyle(.glass) }
        } else {
            if prominent { content.buttonStyle(.borderedProminent) } else { content.buttonStyle(.bordered) }
        }
    }
}

extension View {
    func platter<S: Shape>(_ shape: S, hovered: Bool = false) -> some View { modifier(PlatterBackground(shape: shape, hovered: hovered)) }
    func glassButton(prominent: Bool = false) -> some View { modifier(GlassButtonLook(prominent: prominent)) }
    /// Lets neighbouring glass shapes blend into one another on macOS 26.
    @ViewBuilder func glassGroup(spacing: CGFloat = 8) -> some View {
        if #available(macOS 26.0, *) { GlassEffectContainer(spacing: spacing) { self } } else { self }
    }
}

extension ContactSection {
    var symbol: String {
        switch self {
        case .friends: return "person.2"
        case .groups: return "person.3"
        case .invitations: return "person.crop.circle.badge.plus"
        case .groupInvitations: return "envelope.open"
        case .blocked: return "hand.raised"
        }
    }
}
