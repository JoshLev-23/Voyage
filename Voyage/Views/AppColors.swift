import SwiftUI

extension Color {
    /// Muted teal used for primary calls-to-action (Set Sail, selection
    /// highlights) — replaces the brighter system `.teal`/`.orange`.
    static let voyageAccent = Color(red: 0.11, green: 0.42, blue: 0.46)

    /// Muted red used for storm/interrupt states — replaces the very
    /// saturated system `.red`.
    static let voyageDanger = Color(red: 0.62, green: 0.24, blue: 0.21)

    /// Muted green used for a successful arrival — replaces the very
    /// saturated system `.green`.
    static let voyageSuccess = Color(red: 0.28, green: 0.5, blue: 0.34)
}

// Mirrors Apple's own pattern for `.red`, `.blue`, etc. so these colors
// also resolve via dot-syntax in generic `ShapeStyle` parameter positions
// (e.g. `.foregroundStyle(.voyageAccent)`), not just concrete `Color` ones.
extension ShapeStyle where Self == Color {
    static var voyageAccent: Color { Color.voyageAccent }
    static var voyageDanger: Color { Color.voyageDanger }
    static var voyageSuccess: Color { Color.voyageSuccess }
}
