import SwiftUI

/// The celebration screen shown when a voyage is completed — congratulates
/// the captain and shows live progress toward the next boat unlock and the
/// nearest achievement. `Store` is already updated with this voyage by the
/// time this view appears, so both meters reflect it.
struct VoyageCompleteView: View {
    @EnvironmentObject private var store: Store
    let destinationName: String
    let distanceNM: Int
    let action: () -> Void

    private var nextBoat: Boat? {
        Boat.fleet.first { $0.voyagesRequired > store.completedVoyagesCount }
    }

    private var nextAchievement: Achievement? {
        Achievement.all
            .filter { !$0.isUnlocked(in: store) }
            .max { ratio(for: $0) < ratio(for: $1) }
    }

    private func ratio(for achievement: Achievement) -> Double {
        guard achievement.requirement > 0 else { return 1 }
        return Double(achievement.currentValue(store)) / Double(achievement.requirement)
    }

    var body: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 12)

            Image(systemName: "flag.checkered.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.voyageSuccess)

            VStack(spacing: 6) {
                Text("Voyage Complete!")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                Text("Congrats, Captain — you reached \(destinationName), \(distanceNM) nm sailed.")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            VStack(spacing: 16) {
                if let nextBoat {
                    ProgressMeter(
                        icon: "sailboat.fill",
                        title: "Next Boat: \(nextBoat.name)",
                        subtitle: "\(store.completedVoyagesCount)/\(nextBoat.voyagesRequired)",
                        progress: Double(store.completedVoyagesCount) / Double(max(1, nextBoat.voyagesRequired)),
                        tint: .cyan
                    )
                } else {
                    ProgressMeter(
                        icon: "sailboat.fill",
                        title: "Fleet Complete",
                        subtitle: "All boats unlocked",
                        progress: 1,
                        tint: .cyan
                    )
                }

                if let nextAchievement {
                    ProgressMeter(
                        icon: nextAchievement.systemImage,
                        title: "Next Achievement: \(nextAchievement.title)",
                        subtitle: "\(min(nextAchievement.currentValue(store), nextAchievement.requirement))/\(nextAchievement.requirement)",
                        progress: ratio(for: nextAchievement),
                        tint: .yellow
                    )
                } else {
                    ProgressMeter(
                        icon: "trophy.fill",
                        title: "All Achievements Unlocked",
                        subtitle: "🎉",
                        progress: 1,
                        tint: .yellow
                    )
                }
            }
            .padding(20)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.08)))
            .padding(.horizontal, 24)

            Spacer()

            Button(action: action) {
                Text("Return to Harbor")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .tint(.voyageSuccess)
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
        }
    }
}

private struct ProgressMeter: View {
    let icon: String
    let title: String
    let subtitle: String
    let progress: Double
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Spacer()
                Text(subtitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.65))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.15))
                    Capsule()
                        .fill(tint)
                        .frame(width: geo.size.width * max(0.04, min(1, progress)))
                }
            }
            .frame(height: 8)
        }
    }
}
