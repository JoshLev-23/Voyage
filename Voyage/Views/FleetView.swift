import SwiftUI

struct FleetView: View {
    @EnvironmentObject private var store: Store
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Boats")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.8))
                                .padding(.horizontal, 4)

                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(Boat.fleet) { boat in
                                    let isUnlocked = store.unlockedBoats.contains(where: { $0.id == boat.id })
                                    BoatCard(
                                        boat: boat,
                                        isUnlocked: isUnlocked,
                                        isSelected: boat.id == store.selectedBoatID
                                    )
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        if isUnlocked { store.selectBoat(boat) }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Portholes")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.8))
                                .padding(.horizontal, 4)

                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(PortholeScene.all) { scene in
                                    let isUnlocked = store.unlockedScenes.contains(where: { $0.id == scene.id })
                                    SceneCard(
                                        scene: scene,
                                        isUnlocked: isUnlocked,
                                        isSelected: scene.id == store.selectedSceneID
                                    )
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        if isUnlocked { store.selectScene(scene) }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Text("Fleet")
                        .font(.system(size: 22, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .fixedSize()
                }
                .sharedBackgroundVisibility(.hidden)
            }
        }
    }
}

private struct BoatCard: View {
    let boat: Boat
    let isUnlocked: Bool
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                BoatIconView(kind: boat.icon, color: isUnlocked ? .cyan : Color.white.opacity(0.18))
                    .frame(width: 64, height: 40)

                if !isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(7)
                        .background(Circle().fill(Color.black.opacity(0.55)))
                }
            }
            .frame(height: 48)

            Text(boat.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(isUnlocked ? boat.tagline : "Unlocks after \(boat.voyagesRequired) voyages")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 160)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? Color.cyan.opacity(0.18) : Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.cyan : Color.clear, lineWidth: 2)
        )
        .opacity(isUnlocked ? 1 : 0.85)
    }
}

private struct SceneCard: View {
    let scene: PortholeScene
    let isUnlocked: Bool
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Image(systemName: sceneIcon)
                    .font(.system(size: 26))
                    .foregroundStyle(isUnlocked ? Color.cyan : Color.white.opacity(0.18))
                    .frame(width: 64, height: 40)

                if !isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(7)
                        .background(Circle().fill(Color.black.opacity(0.55)))
                }
            }
            .frame(height: 48)

            Text(scene.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(isUnlocked ? scene.tagline : "Unlocks after \(scene.voyagesRequired) voyages")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 160)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? Color.cyan.opacity(0.18) : Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.cyan : Color.clear, lineWidth: 2)
        )
        .opacity(isUnlocked ? 1 : 0.85)
    }

    private var sceneIcon: String {
        switch scene.kind {
        case .nightWatch: return "moon.stars.fill"
        case .goldenHour: return "sun.horizon.fill"
        case .stormWatch: return "cloud.bolt.rain.fill"
        case .auroraNights: return "sparkles"
        }
    }
}
