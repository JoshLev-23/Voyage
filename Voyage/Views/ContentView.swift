import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: Store
    @StateObject private var session = VoyageSession()
    @StateObject private var ambientSound = AmbientSoundEngine()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("boatfocus.ambientSound") private var ambientSoundEnabled = true

    var body: some View {
        TabView {
            HomeView(session: session)
                .tabItem { Label("Harbor", systemImage: "house.fill") }

            LogbookView()
                .tabItem { Label("Logbook", systemImage: "book.fill") }

            FleetView()
                .tabItem { Label("Fleet", systemImage: "sailboat.fill") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(.cyan)
        .fullScreenCover(isPresented: isVoyageActiveBinding) {
            VoyageInProgressView(session: session, onFinish: dismissVoyage)
                .interactiveDismissDisabled()
        }
        .onAppear {
            if ambientSoundEnabled { ambientSound.start() }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background && session.phase == .sailing {
                session.hitStorm()
            }
            if newPhase == .active {
                if ambientSoundEnabled { ambientSound.start() }
            } else {
                ambientSound.stop()
            }
        }
        .onChange(of: ambientSoundEnabled) { _, enabled in
            enabled ? ambientSound.start() : ambientSound.stop()
        }
        .onChange(of: session.phase) { _, newPhase in
            // Log the moment the voyage resolves (not when the sheet is
            // dismissed) so the completion screen's progress meters already
            // reflect this voyage.
            if newPhase == .arrived || newPhase == .stormed {
                logVoyage()
            }
        }
    }

    private var isVoyageActiveBinding: Binding<Bool> {
        Binding(
            get: { session.phase != .idle },
            set: { isPresented in
                if !isPresented { dismissVoyage() }
            }
        )
    }

    private func logVoyage() {
        guard let destination = session.destination else { return }
        let outcome: VoyageOutcome = session.phase == .arrived ? .completed : .stormed
        let voyage = Voyage(
            id: UUID(),
            destinationName: destination.name,
            distanceNM: destination.distanceNM,
            plannedMinutes: destination.minutes,
            boatName: session.boat.name,
            date: Date(),
            outcome: outcome,
            intention: session.intention
        )
        store.logVoyage(voyage)
    }

    private func dismissVoyage() {
        session.reset()
    }
}

#Preview {
    ContentView()
        .environmentObject(Store())
}
