import SwiftUI

/// A dark "below-deck" backdrop used behind the porthole while sailing —
/// deliberately quiet so it doesn't compete with the window/map.
struct CabinBackground: View {
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color(red: 0.1, green: 0.12, blue: 0.17),
                    Color(red: 0.03, green: 0.04, blue: 0.07)
                ],
                center: .center,
                startRadius: 40,
                endRadius: 420
            )

            VStack(spacing: 26) {
                ForEach(0..<16, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.white.opacity(0.02))
                        .frame(height: 1)
                }
            }
        }
        .ignoresSafeArea()
    }
}
