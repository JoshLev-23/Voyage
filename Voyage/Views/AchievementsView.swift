import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        let unlockedCount = Achievement.all.filter { $0.isUnlocked(in: store) }.count

                        Text("\(unlockedCount) of \(Achievement.all.count) unlocked")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.75))
                            .padding(.top, 4)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(Achievement.all) { achievement in
                                AchievementCard(achievement: achievement, store: store)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

private struct AchievementCard: View {
    let achievement: Achievement
    let store: Store

    private var current: Int { achievement.currentValue(store) }
    private var isUnlocked: Bool { achievement.isUnlocked(in: store) }

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color.yellow.opacity(0.2) : Color.white.opacity(0.05))
                    .frame(width: 56, height: 56)
                Image(systemName: isUnlocked ? achievement.systemImage : "lock.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(isUnlocked ? Color.yellow : Color.secondary)
            }

            Text(achievement.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)

            if !isUnlocked {
                Text("\(min(current, achievement.requirement))/\(achievement.requirement)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.cyan)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 172)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isUnlocked ? Color.yellow.opacity(0.5) : Color.clear, lineWidth: 1.5)
        )
    }
}
