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
            .background(.ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 0.8)
            )
    }
}
