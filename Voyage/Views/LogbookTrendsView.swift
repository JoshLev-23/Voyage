import SwiftUI
import Charts

/// A compact trends section for the Logbook — a calendar heatmap of the
/// last several weeks (like a GitHub contributions graph) plus a weekly
/// nautical-miles bar chart.
struct LogbookTrendsView: View {
    let voyages: [Voyage]

    private let weeksShown = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Focus Streak")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                HStack(alignment: .top, spacing: 4) {
                    ForEach(heatmapWeeks.indices, id: \.self) { weekIndex in
                        VStack(spacing: 4) {
                            ForEach(heatmapWeeks[weekIndex].indices, id: \.self) { dayIndex in
                                heatCell(for: heatmapWeeks[weekIndex][dayIndex])
                            }
                        }
                    }
                }
            }

            if !weeklyTotals.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Nautical Miles by Week")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)

                    Chart(weeklyTotals, id: \.weekStart) { entry in
                        BarMark(
                            x: .value("Week", entry.weekStart, unit: .weekOfYear),
                            y: .value("NM", entry.nm)
                        )
                        .foregroundStyle(Color.voyageAccent)
                        .cornerRadius(3)
                    }
                    .frame(height: 120)
                    .chartXAxis(.hidden)
                    .chartYAxis {
                        AxisMarks(position: .leading) {
                            AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                            AxisValueLabel().foregroundStyle(Color.white.opacity(0.5))
                        }
                    }
                }
            }
        }
    }

    // MARK: - Heatmap

    private var completedByDay: [Date: Int] {
        let calendar = Calendar.current
        var counts: [Date: Int] = [:]
        for voyage in voyages where voyage.outcome == .completed {
            let day = calendar.startOfDay(for: voyage.date)
            counts[day, default: 0] += 1
        }
        return counts
    }

    /// Weeks of 7 optional days (nil = padding before the first day shown).
    private var heatmapWeeks: [[Date?]] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        var days: [Date] = []
        for offset in stride(from: weeksShown * 7 - 1, through: 0, by: -1) {
            if let day = calendar.date(byAdding: .day, value: -offset, to: today) {
                days.append(day)
            }
        }
        guard let firstDay = days.first else { return [] }

        let leadingPad = calendar.component(.weekday, from: firstDay) - 1
        var cells: [Date?] = Array(repeating: nil, count: max(0, leadingPad)) + days.map { Optional($0) }
        while cells.count % 7 != 0 {
            cells.append(nil)
        }

        var weeks: [[Date?]] = []
        var index = 0
        while index < cells.count {
            weeks.append(Array(cells[index..<min(index + 7, cells.count)]))
            index += 7
        }
        return weeks
    }

    private func heatCell(for day: Date?) -> some View {
        let count = day.flatMap { completedByDay[$0] } ?? 0
        return RoundedRectangle(cornerRadius: 3)
            .fill(day == nil ? Color.clear : heatColor(for: count))
            .frame(width: 14, height: 14)
    }

    private func heatColor(for count: Int) -> Color {
        switch count {
        case 0: return Color.white.opacity(0.08)
        case 1: return Color.voyageAccent.opacity(0.45)
        case 2: return Color.voyageAccent.opacity(0.7)
        default: return Color.voyageAccent
        }
    }

    // MARK: - Weekly totals

    private var weeklyTotals: [(weekStart: Date, nm: Int)] {
        let calendar = Calendar.current
        var totals: [Date: Int] = [:]
        for voyage in voyages where voyage.outcome == .completed {
            guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: voyage.date)?.start else { continue }
            totals[weekStart, default: 0] += voyage.distanceNM
        }
        return totals.keys.sorted().suffix(8).map { ($0, totals[$0] ?? 0) }
    }
}
