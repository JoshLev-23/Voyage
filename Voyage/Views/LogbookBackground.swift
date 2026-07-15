import SwiftUI

/// A dark leather-journal backdrop for the Logbook tab — warm browns
/// instead of the app's usual ocean blues, so it reads like a captain's
/// logbook rather than another utility screen.
struct LogbookBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.24, green: 0.15, blue: 0.08),
                    Color(red: 0.13, green: 0.08, blue: 0.045)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Faint weathered-timber grain, like a captain's writing desk.
            VStack(spacing: 22) {
                ForEach(0..<20, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.black.opacity(0.07))
                        .frame(height: 1)
                }
            }

            RadialGradient(
                colors: [Color.black.opacity(0), Color.black.opacity(0.48)],
                center: .center,
                startRadius: 150,
                endRadius: 440
            )
        }
        .ignoresSafeArea()
    }
}
