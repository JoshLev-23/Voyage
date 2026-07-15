import SwiftUI

struct VoyageInProgressView: View {
    @EnvironmentObject private var store: Store
    @ObservedObject var session: VoyageSession
    var onFinish: () -> Void
    @State private var showAbandonConfirm = false
    @State private var isMapExpanded = false
    @Namespace private var mapNamespace
    @State private var activeToast: FlavorToast?
    @State private var firedMilestones: Set<Int> = []

    var body: some View {
        ZStack {
            switch session.phase {
            case .sailing, .anchored:
                CabinBackground()
                sailingView
            case .arrived:
                OceanBackground()
                VoyageCompleteView(
                    destinationName: session.destination?.name ?? "your destination",
                    distanceNM: session.destination?.distanceNM ?? 0,
                    action: onFinish
                )
            case .stormed:
                OceanBackground()
                VoyageResultView(
                    title: "Storm ahead",
                    message: "You left the wheel and had to turn back to harbor.",
                    systemImage: "cloud.bolt.rain.fill",
                    tint: .voyageDanger,
                    buttonTitle: "Return to Harbor",
                    action: onFinish
                )
            case .idle:
                EmptyView()
            }
        }
    }

    private var sailingView: some View {
        ZStack {
            VStack(spacing: 18) {
                Spacer(minLength: 8)

                Text(session.destination?.name ?? "")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
                    .textCase(.uppercase)
                    .tracking(1.5)

                PortholeView(kind: store.selectedScene.kind)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 300)
                    .padding(.horizontal, 24)

                Text(timeString(session.remainingSeconds))
                    .font(.system(size: 50, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .monospacedDigit()

                if session.phase == .anchored {
                    Label("Anchored", systemImage: "anchor")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.7))
                } else {
                    Text("\(Int(session.progress * 100))% of the way there")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.55))
                }

                Spacer()

                Button(role: .destructive) {
                    showAbandonConfirm = true
                } label: {
                    Text("Abandon Voyage")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.white.opacity(0.5))
                        .underline()
                }
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)

            if session.phase == .anchored || session.canAnchor {
                VStack {
                    Spacer()
                    HStack {
                        anchorControl
                        Spacer()
                    }
                }
                .padding(.leading, 16)
                .padding(.bottom, 92)
            }

            if !isMapExpanded {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VoyageMapView(
                            progress: session.progress,
                            boatIcon: session.boat.icon,
                            destinationName: session.destination?.name ?? "Destination",
                            compact: true
                        )
                        .matchedGeometryEffect(id: "voyageMap", in: mapNamespace)
                        .frame(width: 150, height: 108)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                                isMapExpanded = true
                            }
                        }
                    }
                }
                .padding(.trailing, 16)
                .padding(.bottom, 92)
            }

            if isMapExpanded {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                            isMapExpanded = false
                        }
                    }

                VoyageMapView(
                    progress: session.progress,
                    boatIcon: session.boat.icon,
                    destinationName: session.destination?.name ?? "Destination",
                    compact: false
                )
                .matchedGeometryEffect(id: "voyageMap", in: mapNamespace)
                .frame(width: 320, height: 280)
                .shadow(radius: 20)
                .onTapGesture {
                    // Absorb taps so tapping the map itself doesn't dismiss it.
                }
            }

            if let toast = activeToast {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: toast.icon)
                            .foregroundStyle(.cyan)
                        Text(toast.text)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 8)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(10)
                .allowsHitTesting(false)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: activeToast)
        .confirmationDialog(
            "Turn back now? This voyage will be logged as stormed.",
            isPresented: $showAbandonConfirm,
            titleVisibility: .visible
        ) {
            Button("Abandon Voyage", role: .destructive) { session.hitStorm() }
            Button("Keep Sailing", role: .cancel) {}
        }
        .onChange(of: session.progress) { _, newProgress in
            checkFlavorEvent(progress: newProgress)
        }
    }

    private func checkFlavorEvent(progress: Double) {
        let percent = Int(progress * 100)
        for milestone in [25, 50, 75] where percent >= milestone && !firedMilestones.contains(milestone) {
            firedMilestones.insert(milestone)
            let toast = FlavorEvent.random()
            activeToast = toast

            Task {
                try? await Task.sleep(for: .seconds(3.5))
                // Only clear if a newer toast hasn't already replaced this one.
                if activeToast?.id == toast.id {
                    activeToast = nil
                }
            }
        }
    }

    @ViewBuilder
    private var anchorControl: some View {
        if session.phase == .anchored {
            Button {
                withAnimation { session.weighAnchor() }
            } label: {
                Label("Weigh Anchor", systemImage: "arrow.up.circle.fill")
                    .font(.footnote.weight(.bold))
            }
            .buttonStyle(.borderedProminent)
            .tint(.voyageAccent)
        } else if session.canAnchor {
            Button {
                withAnimation { session.anchor() }
            } label: {
                Label("Anchor", systemImage: "anchor")
                    .font(.footnote.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(.white.opacity(0.8))
            .background(.ultraThinMaterial, in: Capsule())
        }
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

/// A brief toast shown at flavor-event milestones during a voyage.
private struct FlavorToast: Identifiable, Equatable {
    let id = UUID()
    let icon: String
    let text: String
}

private enum FlavorEvent {
    static let all: [FlavorToast] = [
        FlavorToast(icon: "bird.fill", text: "Gulls circling the mast — land can't be far."),
        FlavorToast(icon: "water.waves", text: "A pod of dolphins races alongside the bow."),
        FlavorToast(icon: "wind", text: "A steady tailwind fills the sails."),
        FlavorToast(icon: "moon.stars.fill", text: "Stars are breaking through the clouds."),
        FlavorToast(icon: "sparkles", text: "Bioluminescent waves glow in your wake."),
        FlavorToast(icon: "cloud.sun.fill", text: "Skies are clearing to the west."),
        FlavorToast(icon: "binoculars.fill", text: "Lookout spots a distant lighthouse."),
        FlavorToast(icon: "star.fill", text: "Clear night — the stars are out in force.")
    ]

    static func random() -> FlavorToast {
        all.randomElement() ?? all[0]
    }
}
