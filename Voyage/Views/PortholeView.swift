import SwiftUI

/// A ship porthole looking out onto an animated ocean — the boat
/// equivalent of "looking out the plane window." This is the primary
/// visual during an active voyage. Renders one of four unlockable scenes.
struct PortholeView: View {
    var kind: PortholeSceneKind = .nightWatch

    @State private var wavePhase1 = 0.0
    @State private var wavePhase2 = 0.0
    @State private var wavePhase3 = 0.0
    @State private var twinkle = false
    @State private var lightningFlash = false
    @State private var auroraDrift = 0.0
    @State private var lightningTask: Task<Void, Never>?

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)

            ZStack {
                scene(diameter: size)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.14), .clear, .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )

                rim(diameter: size)
            }
            .frame(width: size, height: size)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .onAppear(perform: startAnimations)
        .onDisappear {
            lightningTask?.cancel()
            lightningTask = nil
        }
    }

    private func startAnimations() {
        withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
            wavePhase1 = .pi * 2
        }
        withAnimation(.linear(duration: 7).repeatForever(autoreverses: false)) {
            wavePhase2 = .pi * 2
        }
        withAnimation(.linear(duration: 5).repeatForever(autoreverses: false)) {
            wavePhase3 = .pi * 2
        }
        withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
            twinkle = true
        }
        withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
            auroraDrift = 1
        }
        if kind == .stormWatch {
            scheduleLightning()
        }
    }

    private func scheduleLightning() {
        lightningTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(.random(in: 2.5...5.5)))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.08)) { lightningFlash = true }
                try? await Task.sleep(for: .seconds(0.12))
                guard !Task.isCancelled else { return }
                withAnimation(.easeIn(duration: 0.3)) { lightningFlash = false }
            }
        }
    }

    // MARK: - Scene

    @ViewBuilder
    private func scene(diameter: CGFloat) -> some View {
        ZStack {
            skyGradient

            switch kind {
            case .nightWatch:
                Stars(twinkle: twinkle)
                moon(diameter: diameter, color: .white.opacity(0.85), glow: .white)
            case .goldenHour:
                sun(diameter: diameter)
            case .stormWatch:
                Color.white.opacity(lightningFlash ? 0.5 : 0)
                Stars(twinkle: twinkle, opacity: 0.25)
            case .auroraNights:
                Stars(twinkle: twinkle)
                AuroraRibbons(drift: auroraDrift)
                moon(diameter: diameter, color: .white.opacity(0.7), glow: .cyan)
            }

            PortholeWave(phase: wavePhase1, amplitude: waveAmplitude, baseline: 0.64)
                .fill(waveColors.0)
            PortholeWave(phase: wavePhase2, amplitude: waveAmplitude + 4, baseline: 0.72)
                .fill(waveColors.1)
            PortholeWave(phase: wavePhase3, amplitude: waveAmplitude + 8, baseline: 0.82)
                .fill(waveColors.2)
        }
    }

    private var skyGradient: LinearGradient {
        switch kind {
        case .nightWatch:
            return LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.05, blue: 0.14),
                    Color(red: 0.03, green: 0.14, blue: 0.26),
                    Color(red: 0.06, green: 0.28, blue: 0.38)
                ],
                startPoint: .top, endPoint: .bottom
            )
        case .goldenHour:
            return LinearGradient(
                colors: [
                    Color(red: 0.32, green: 0.12, blue: 0.28),
                    Color(red: 0.62, green: 0.28, blue: 0.22),
                    Color(red: 0.85, green: 0.52, blue: 0.28)
                ],
                startPoint: .top, endPoint: .bottom
            )
        case .stormWatch:
            return LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.1, blue: 0.12),
                    Color(red: 0.14, green: 0.18, blue: 0.2),
                    Color(red: 0.16, green: 0.26, blue: 0.26)
                ],
                startPoint: .top, endPoint: .bottom
            )
        case .auroraNights:
            return LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.04, blue: 0.1),
                    Color(red: 0.02, green: 0.1, blue: 0.16),
                    Color(red: 0.04, green: 0.18, blue: 0.24)
                ],
                startPoint: .top, endPoint: .bottom
            )
        }
    }

    private var waveColors: (Color, Color, Color) {
        switch kind {
        case .nightWatch:
            return (
                Color(red: 0.06, green: 0.34, blue: 0.44).opacity(0.9),
                Color(red: 0.04, green: 0.24, blue: 0.34),
                Color(red: 0.02, green: 0.16, blue: 0.24)
            )
        case .goldenHour:
            return (
                Color(red: 0.55, green: 0.3, blue: 0.24).opacity(0.9),
                Color(red: 0.38, green: 0.2, blue: 0.22),
                Color(red: 0.22, green: 0.12, blue: 0.2)
            )
        case .stormWatch:
            return (
                Color(red: 0.2, green: 0.28, blue: 0.28).opacity(0.92),
                Color(red: 0.13, green: 0.2, blue: 0.2),
                Color(red: 0.07, green: 0.12, blue: 0.13)
            )
        case .auroraNights:
            return (
                Color(red: 0.05, green: 0.28, blue: 0.32).opacity(0.9),
                Color(red: 0.03, green: 0.2, blue: 0.26),
                Color(red: 0.02, green: 0.12, blue: 0.18)
            )
        }
    }

    private var waveAmplitude: Double {
        kind == .stormWatch ? 16 : 9
    }

    private func moon(diameter: CGFloat, color: Color, glow: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: diameter * 0.14, height: diameter * 0.14)
            .blur(radius: 1)
            .shadow(color: glow.opacity(0.5), radius: 14)
            .offset(x: diameter * 0.22, y: -diameter * 0.26)
    }

    private func sun(diameter: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(red: 1, green: 0.85, blue: 0.5), Color(red: 0.95, green: 0.5, blue: 0.25)],
                    center: .center, startRadius: 0, endRadius: diameter * 0.14
                )
            )
            .frame(width: diameter * 0.26, height: diameter * 0.26)
            .shadow(color: .orange.opacity(0.6), radius: 20)
            .offset(x: diameter * 0.02, y: diameter * 0.02)
    }

    private func rim(diameter: CGFloat) -> some View {
        ZStack {
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color(red: 0.55, green: 0.42, blue: 0.2),
                            Color(red: 0.88, green: 0.75, blue: 0.42),
                            Color(red: 0.5, green: 0.38, blue: 0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: diameter * 0.05
                )

            ForEach(0..<10, id: \.self) { i in
                let angle = Double(i) / 10 * 2 * Double.pi
                Circle()
                    .fill(Color(red: 0.35, green: 0.26, blue: 0.12))
                    .frame(width: diameter * 0.025, height: diameter * 0.025)
                    .offset(
                        x: cos(angle) * diameter * 0.475,
                        y: sin(angle) * diameter * 0.475
                    )
            }
        }
    }
}

private struct PortholeWave: Shape {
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
        let wavelength = Double(rect.width) / 1.4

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

private struct Stars: View {
    let twinkle: Bool
    var opacity: Double = 0.9

    private static let positions: [CGPoint] = [
        CGPoint(x: 0.08, y: 0.12), CGPoint(x: 0.18, y: 0.28), CGPoint(x: 0.27, y: 0.08),
        CGPoint(x: 0.35, y: 0.34), CGPoint(x: 0.42, y: 0.15), CGPoint(x: 0.5, y: 0.06),
        CGPoint(x: 0.58, y: 0.22), CGPoint(x: 0.63, y: 0.4), CGPoint(x: 0.72, y: 0.12),
        CGPoint(x: 0.8, y: 0.3), CGPoint(x: 0.88, y: 0.18), CGPoint(x: 0.15, y: 0.45),
        CGPoint(x: 0.05, y: 0.35), CGPoint(x: 0.48, y: 0.42), CGPoint(x: 0.3, y: 0.5)
    ]

    var body: some View {
        GeometryReader { geo in
            ForEach(0..<Self.positions.count, id: \.self) { i in
                Circle()
                    .fill(Color.white.opacity(twinkle ? opacity : opacity * 0.4))
                    .frame(width: 2, height: 2)
                    .position(
                        x: Self.positions[i].x * geo.size.width,
                        y: Self.positions[i].y * geo.size.height
                    )
            }
        }
    }
}

/// Two drifting ribbons of light for the Aurora Nights scene.
private struct AuroraRibbons: View {
    let drift: Double

    var body: some View {
        GeometryReader { geo in
            ZStack {
                AuroraRibbonShape(phase: drift, amplitude: 14, baseline: 0.22)
                    .fill(
                        LinearGradient(
                            colors: [Color.green.opacity(0.0), Color.green.opacity(0.35), Color.mint.opacity(0.0)],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(height: geo.size.height * 0.3)
                    .offset(y: geo.size.height * 0.08)

                AuroraRibbonShape(phase: drift * 1.4, amplitude: 10, baseline: 0.3)
                    .fill(
                        LinearGradient(
                            colors: [Color.purple.opacity(0.0), Color.purple.opacity(0.28), Color.cyan.opacity(0.0)],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(height: geo.size.height * 0.24)
                    .offset(y: geo.size.height * 0.18)
            }
        }
    }
}

private struct AuroraRibbonShape: Shape {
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
        let wavelength = Double(rect.width) / 0.9

        path.move(to: CGPoint(x: 0, y: baseY))
        var x: CGFloat = 0
        while x <= rect.width {
            let relativeX = Double(x) / wavelength
            let y = baseY + sin(relativeX * 2 * .pi + phase * 2 * .pi) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
            x += 3
        }
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 0))
        path.closeSubpath()
        return path
    }
}
