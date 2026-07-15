import SwiftUI

/// A nautical-chart card showing the boat's position along a curved route
/// from Home Harbor to the current destination, driven by `progress`
/// (0...1). Renders as a small corner card by default, or larger/more
/// legible detail when `compact` is false (used for the expanded view).
struct VoyageMapView: View {
    let progress: Double
    let boatIcon: BoatIconKind
    let destinationName: String
    var compact: Bool = true

    private var labelFontSize: CGFloat { compact ? 8 : 14 }
    private var labelPadding: CGFloat { compact ? 6 : 10 }
    private var pinIconSize: CGFloat { compact ? 9 : 15 }
    private var pinPadding: CGFloat { compact ? 3 : 6 }
    private var boatSize: CGSize { compact ? CGSize(width: 20, height: 12) : CGSize(width: 34, height: 20) }
    private var gridStep: CGFloat { compact ? 18 : 30 }
    private var routeLineWidth: CGFloat { compact ? 1.5 : 2.5 }
    private var wakeLineWidth: CGFloat { compact ? 2 : 3.5 }
    private var islandDiameter: CGFloat { compact ? 5 : 9 }
    private var cornerRadius: CGFloat { compact ? 16 : 22 }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let p0 = startPoint(in: size)
            let p1 = controlPoint(in: size)
            let p2 = endPoint(in: size)
            let route = routePath(p0: p0, p1: p1, p2: p2)
            let clampedProgress = max(0, min(1, progress))
            let boatPoint = bezierPoint(clampedProgress, p0: p0, p1: p1, p2: p2)

            ZStack {
                ChartGridBackground(step: gridStep)

                islandDot(at: CGPoint(x: size.width * 0.32, y: size.height * 0.58), diameter: islandDiameter)
                islandDot(at: CGPoint(x: size.width * 0.6, y: size.height * 0.3), diameter: islandDiameter * 0.8)

                route
                    .stroke(style: StrokeStyle(lineWidth: routeLineWidth, dash: [4, 5]))
                    .foregroundStyle(.white.opacity(0.3))

                route.trimmedPath(from: 0, to: max(0.001, clampedProgress))
                    .stroke(style: StrokeStyle(lineWidth: wakeLineWidth, lineCap: .round))
                    .foregroundStyle(Color.cyan.opacity(0.9))

                MapPin(systemImage: "house.fill", iconSize: pinIconSize, padding: pinPadding)
                    .position(p0)

                MapPin(systemImage: "mappin.circle.fill", iconSize: pinIconSize, padding: pinPadding)
                    .position(p2)

                BoatIconView(kind: boatIcon, color: .white)
                    .frame(width: boatSize.width, height: boatSize.height)
                    .shadow(radius: 2)
                    .position(boatPoint)
            }
        }
        .overlay(alignment: .topLeading) {
            Text(destinationName)
                .font(.system(size: labelFontSize, weight: .bold))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(1)
                .padding(labelPadding)
        }
        .background(RoundedRectangle(cornerRadius: cornerRadius).fill(Color.black.opacity(0.45)))
        .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(Color.white.opacity(0.15), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private func startPoint(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * 0.15, y: size.height * 0.85)
    }

    private func endPoint(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * 0.85, y: size.height * 0.22)
    }

    private func controlPoint(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * 0.5, y: size.height * 0.05)
    }

    private func routePath(p0: CGPoint, p1: CGPoint, p2: CGPoint) -> Path {
        var path = Path()
        path.move(to: p0)
        path.addQuadCurve(to: p2, control: p1)
        return path
    }

    private func bezierPoint(_ t: Double, p0: CGPoint, p1: CGPoint, p2: CGPoint) -> CGPoint {
        let mt = 1 - t
        let x = mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x
        let y = mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y
        return CGPoint(x: x, y: y)
    }

    private func islandDot(at point: CGPoint, diameter: CGFloat) -> some View {
        Circle()
            .fill(Color.green.opacity(0.45))
            .frame(width: diameter, height: diameter)
            .position(point)
    }
}

private struct MapPin: View {
    let systemImage: String
    let iconSize: CGFloat
    let padding: CGFloat

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: iconSize, weight: .bold))
            .foregroundStyle(.white)
            .padding(padding)
            .background(Circle().fill(Color.black.opacity(0.4)))
    }
}

private struct ChartGridBackground: View {
    let step: CGFloat

    var body: some View {
        Canvas { context, size in
            var x: CGFloat = 0
            while x <= size.width {
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                context.stroke(path, with: .color(.white.opacity(0.05)), lineWidth: 1)
                x += step
            }
            var y: CGFloat = 0
            while y <= size.height {
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(path, with: .color(.white.opacity(0.05)), lineWidth: 1)
                y += step
            }
        }
    }
}
