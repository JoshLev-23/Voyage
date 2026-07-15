import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: Store
    @ObservedObject var session: VoyageSession
    @State private var selectedDestination: Destination = Destination.all[1]
    @State private var showAchievements = false
    @State private var intention = ""
    @FocusState private var isIntentionFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                OceanBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        boatCard
                        statsStrip
                        nextUnlockCard
                        intentionField
                        destinationPicker
                        setSailButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Text("Voyage")
                        .font(.system(size: 22, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .fixedSize()
                }
                .sharedBackgroundVisibility(.hidden)

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showAchievements = true
                    } label: {
                        Image(systemName: "trophy.fill")
                            .foregroundStyle(.yellow)
                    }
                    .accessibilityLabel("Achievements")
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .sheet(isPresented: $showAchievements) {
                AchievementsView()
            }
        }
    }

    private var boatCard: some View {
        VStack(spacing: 8) {
            FloatingBoat(icon: store.selectedBoat.icon)
                .frame(width: 100, height: 70)
            Text(store.selectedBoat.name)
                .font(.headline)
                .foregroundStyle(.white)
            Text("Departing Home Harbor")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.top, 12)
    }

    private var statsStrip: some View {
        HStack(spacing: 12) {
            HomeStat(icon: "sailboat.fill", value: "\(store.completedVoyagesCount)", label: "Voyages")
            HomeStat(icon: "location.fill", value: "\(store.totalDistanceSailed)", label: "NM Sailed")
            HomeStat(icon: "flame.fill", value: "\(store.currentStreak)", label: "Day Streak")
        }
    }

    private var nextUnlockCard: some View {
        Group {
            if let next = Boat.fleet.first(where: { $0.voyagesRequired > store.completedVoyagesCount }) {
                HStack(spacing: 12) {
                    Image(systemName: "lock.open.fill")
                        .foregroundStyle(.cyan)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(next.voyagesRequired - store.completedVoyagesCount) voyages to unlock")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                        Text(next.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    BoatIconView(kind: next.icon, color: .white.opacity(0.5))
                        .frame(width: 34, height: 22)
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.yellow)
                    Text("Fleet complete — every boat unlocked.")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private var intentionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What are you focusing on?")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            TextField(
                "",
                text: $intention,
                prompt: Text("Optional — e.g. \"Writing report\"").foregroundStyle(.white.opacity(0.35))
            )
            .focused($isIntentionFocused)
            .submitLabel(.done)
            .onSubmit { isIntentionFocused = false }
            .foregroundStyle(.white)
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.08)))
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var destinationPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Choose your voyage")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            VStack(spacing: 8) {
                ForEach(Destination.all) { destination in
                    DestinationRow(
                        destination: destination,
                        isSelected: destination.id == selectedDestination.id
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { selectedDestination = destination }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var setSailButton: some View {
        Button {
            let trimmedIntention = intention.trimmingCharacters(in: .whitespacesAndNewlines)
            session.begin(
                destination: selectedDestination,
                boat: store.selectedBoat,
                intention: trimmedIntention.isEmpty ? nil : trimmedIntention
            )
            intention = ""
        } label: {
            Label("Set Sail", systemImage: "arrow.right.circle.fill")
                .font(.title3.weight(.bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .tint(.voyageAccent)
    }
}

private struct HomeStat: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(.cyan)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct DestinationRow: View {
    let destination: Destination
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(destination.name)
                    .font(.body.weight(.medium))
                HStack(spacing: 4) {
                    Text("\(destination.minutes) min • \(destination.distanceNM) nm")
                    if destination.canBeAnchored {
                        Image(systemName: "anchor")
                            .font(.system(size: 9))
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.voyageAccent)
            }
        }
        .padding(10)
        .background(
            isSelected ? Color.voyageAccent.opacity(0.22) : Color.clear,
            in: RoundedRectangle(cornerRadius: 10)
        )
    }
}

/// The current boat, gently bobbing on a small wave — used at the top of
/// the Harbor screen.
private struct FloatingBoat: View {
    let icon: BoatIconKind
    @State private var bob = false

    var body: some View {
        ZStack {
            SmallWaveShape()
                .fill(Color.white.opacity(0.28))
                .frame(width: 96, height: 12)
                .offset(y: 26)

            SmallWaveShape()
                .fill(Color.white.opacity(0.16))
                .frame(width: 74, height: 9)
                .offset(x: 6, y: 31)

            BoatIconView(kind: icon)
                .frame(width: 84, height: 56)
                .shadow(radius: 6)
                .offset(y: bob ? -4 : 3)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                bob = true
            }
        }
    }
}

private struct SmallWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: 0, y: h * 0.5))
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.5),
            control1: CGPoint(x: w * 0.15, y: 0),
            control2: CGPoint(x: w * 0.35, y: h)
        )
        path.addCurve(
            to: CGPoint(x: w, y: h * 0.5),
            control1: CGPoint(x: w * 0.65, y: 0),
            control2: CGPoint(x: w * 0.85, y: h)
        )
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.closeSubpath()
        return path
    }
}
