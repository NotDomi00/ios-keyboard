import SwiftUI

extension View {

    /// Apple Liquid Glass panel (`.glassEffect` on iOS 26+), `.ultraThinMaterial` elsewhere.
    @ViewBuilder
    func glassPanel(cornerRadius: CGFloat = 22,
                    tint: Color? = nil,
                    interactive: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(glassValue(tint: tint, interactive: interactive),
                             in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            legacyPanel(cornerRadius: cornerRadius)
        }
        #else
        legacyPanel(cornerRadius: cornerRadius)
        #endif
    }

    /// Same idea but clipped to a circle — for round icon buttons.
    @ViewBuilder
    func glassCircle(tint: Color? = nil, interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(glassValue(tint: tint, interactive: interactive), in: Circle())
        } else {
            legacyCircle()
        }
        #else
        legacyCircle()
        #endif
    }

    #if compiler(>=6.2)
    @available(iOS 26.0, *)
    private func glassValue(tint: Color?, interactive: Bool) -> Glass {
        var glass = Glass.regular
        if let tint { glass = glass.tint(tint) }
        if interactive { glass = glass.interactive() }
        return glass
    }
    #endif

    private func legacyPanel(cornerRadius: CGFloat) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
                    )
            )
    }

    private func legacyCircle() -> some View {
        self
            .background(
                Circle()
                    .fill(.ultraThinMaterial)
                    .overlay(Circle().stroke(Color.white.opacity(0.14), lineWidth: 0.8))
            )
    }
}

/// Small dark "key cap" used for the keyboard's bottom bar.
struct KeyCapStyle: ButtonStyle {
    var tint: Color? = nil
    var minWidth: CGFloat? = nil
    var height: CGFloat = 46

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: minWidth == nil ? .infinity : nil)
            .frame(width: minWidth, height: height)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.26 : 0.13))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.10), lineWidth: 0.6)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
