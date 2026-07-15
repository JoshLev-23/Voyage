import SwiftUI

/// A small hand-drawn silhouette for each boat in the fleet, scaled to
/// fill whatever frame it's given — used the way `Image(systemName:)`
/// was before, but each boat actually looks like its type (dinghy,
/// sailboat, trawler, yacht, cargo freighter, ocean liner).
struct BoatIconView: View {
    let kind: BoatIconKind
    var color: Color = .white

    private var designSize: CGSize {
        switch kind {
        case .dinghy: return CGSize(width: 90, height: 50)
        case .sailboat: return CGSize(width: 90, height: 62)
        case .trawler: return CGSize(width: 96, height: 52)
        case .yacht: return CGSize(width: 110, height: 46)
        case .cargo: return CGSize(width: 116, height: 48)
        case .liner: return CGSize(width: 128, height: 56)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / designSize.width, geo.size.height / designSize.height)
            content
                .frame(width: designSize.width, height: designSize.height)
                .scaleEffect(scale)
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case .dinghy: DinghyIcon(color: color)
        case .sailboat: SailboatIcon(color: color)
        case .trawler: TrawlerIcon(color: color)
        case .yacht: YachtIcon(color: color)
        case .cargo: CargoIcon(color: color)
        case .liner: LinerIcon(color: color)
        }
    }
}

// MARK: - Shared pieces

/// A simple boat-hull silhouette (flat deck line, curved keel) reused at
/// different sizes across every icon below.
private struct HullShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: w, y: 0))
        path.addLine(to: CGPoint(x: w * 0.88, y: h))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.12, y: h),
            control: CGPoint(x: w * 0.5, y: h * 1.35)
        )
        path.addLine(to: CGPoint(x: 0, y: 0))
        path.closeSubpath()
        return path
    }
}

private struct SailTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Individual boats

/// Tiny rowboat — just a small hull and a pair of crossed oars. No mast,
/// no cabin, deliberately the simplest silhouette of the fleet.
private struct DinghyIcon: View {
    let color: Color

    var body: some View {
        ZStack {
            Rectangle()
                .fill(color.opacity(0.85))
                .frame(width: 3, height: 44)
                .rotationEffect(.degrees(30))
                .offset(x: -9, y: -6)
            Rectangle()
                .fill(color.opacity(0.85))
                .frame(width: 3, height: 44)
                .rotationEffect(.degrees(-30))
                .offset(x: 9, y: -6)

            HullShape()
                .fill(color)
                .frame(width: 64, height: 20)
                .offset(y: 15)
        }
        .frame(width: 90, height: 50)
    }
}

/// Classic single-mast sailboat: hull, mast, one leaning sail.
private struct SailboatIcon: View {
    let color: Color

    var body: some View {
        ZStack {
            SailTriangle()
                .fill(color.opacity(0.92))
                .frame(width: 32, height: 44)
                .offset(x: 9, y: -11)

            Rectangle()
                .fill(color)
                .frame(width: 2.5, height: 52)
                .offset(x: -6, y: -6)

            HullShape()
                .fill(color)
                .frame(width: 66, height: 18)
                .offset(y: 22)
        }
        .frame(width: 90, height: 62)
    }
}

/// Working fishing boat: wide flat hull, small wheelhouse cabin, short
/// antenna mast — no sail.
private struct TrawlerIcon: View {
    let color: Color

    var body: some View {
        ZStack {
            Rectangle()
                .fill(color.opacity(0.85))
                .frame(width: 2, height: 22)
                .offset(x: 20, y: -14)

            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 26, height: 22)
                .offset(x: -16, y: -3)

            HullShape()
                .fill(color)
                .frame(width: 86, height: 24)
                .offset(y: 18)
        }
        .frame(width: 96, height: 52)
    }
}

/// Sleek low hull with a tiered cabin and a row of small portholes.
private struct YachtIcon: View {
    let color: Color

    var body: some View {
        ZStack {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(Color.black.opacity(0.28))
                        .frame(width: 4, height: 4)
                }
            }
            .offset(y: 2)

            RoundedRectangle(cornerRadius: 4)
                .fill(color.opacity(0.9))
                .frame(width: 28, height: 10)
                .offset(x: 6, y: -9)

            RoundedRectangle(cornerRadius: 6)
                .fill(color)
                .frame(width: 54, height: 16)
                .offset(y: 1)

            HullShape()
                .fill(color)
                .frame(width: 100, height: 16)
                .offset(y: 19)
        }
        .frame(width: 110, height: 46)
    }
}

/// Boxy hull carrying a row of stacked shipping containers plus a bridge
/// tower toward the stern.
private struct CargoIcon: View {
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 14, height: 24)
                .offset(x: 44, y: -6)

            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(color.opacity(i.isMultiple(of: 2) ? 0.95 : 0.62))
                        .frame(width: 14, height: 16)
                }
            }
            .offset(x: -10, y: -1)

            HullShape()
                .fill(color)
                .frame(width: 104, height: 20)
                .offset(y: 20)
        }
        .frame(width: 116, height: 48)
    }
}

/// Large hull with stepped decks narrowing toward the top and a tall
/// funnel — the biggest, most detailed silhouette in the fleet.
private struct LinerIcon: View {
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 8, height: 20)
                .offset(x: 6, y: -30)

            RoundedRectangle(cornerRadius: 3)
                .fill(color.opacity(0.85))
                .frame(width: 34, height: 10)
                .offset(y: -18)

            RoundedRectangle(cornerRadius: 4)
                .fill(color.opacity(0.9))
                .frame(width: 60, height: 12)
                .offset(y: -7)

            RoundedRectangle(cornerRadius: 4)
                .fill(color)
                .frame(width: 90, height: 14)
                .offset(y: 5)

            HullShape()
                .fill(color)
                .frame(width: 116, height: 22)
                .offset(y: 23)
        }
        .frame(width: 128, height: 56)
    }
}
