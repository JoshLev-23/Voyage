import SwiftUI

/// A richer animated ocean backdrop — three wave layers moving at
/// different speeds/depths over a deep blue-teal gradient, used behind
/// the Harbor screen and voyage arrival/storm screens.
struct OceanBackground: View {
    @State private var phase1 = 0.0
    @State private var phase2 = 0.0
    @State private var phase3 = 0.0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.16, blue: 0.3),
                    Color(red: 0.04, green: 0.3, blue: 0.4),
                    Color(red: 0.06, green: 0.44, blue: 0.48)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            OceanWaveShape(phase: phase3, amplitude: 16, baseline: 0.56)
                .fill(Color(red: 0.05, green: 0.38, blue: 0.44).opacity(0.55))
                .ignoresSafeArea()

            OceanWaveShape(phase: phase2, amplitude: 13, baseline: 0.68)
                .fill(Color(red: 0.04, green: 0.28, blue: 0.36).opacity(0.75))
                .ignoresSafeArea()

            OceanWaveShape(phase: phase1, amplitude: 10, baseline: 0.8)
                .fill(Color(red: 0.02, green: 0.19, blue: 0.26))
                .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.linear(duration: 9).repeatForever(autoreverses: false)) {
                phase1 = .pi * 2
            }
            withAnimation(.linear(duration: 6.5).repeatForever(autoreverses: false)) {
                phase2 = .pi * 2
            }
            withAnimation(.linear(duration: 5).repeatForever(autoreverses: false)) {
                phase3 = .pi * 2
            }
        }
    }
}

private struct OceanWaveShape: Shape {
    var phase: Double
    let amplitude: Double
    let baseline: Double

    var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let baseY = rect.height * baseline
        let wavelength = Double(rect.width) / 1.3

        path.move(to: CGPoint(x: 0, y: baseY))
        var x: CGFloat = 0
        while x <= rect.width {
            let relativeX = Double(x) / wavelength
            let y = baseY + sin(relativeX * 2 * .pi + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
            x += 2
        }
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}
