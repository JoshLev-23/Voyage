import SwiftUI

/// Shared flat dark gradient used behind utility screens (Settings,
/// Achievements) — quieter than the animated ocean/porthole views.
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.03, green: 0.05, blue: 0.1),
                Color(red: 0.05, green: 0.1, blue: 0.16)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
