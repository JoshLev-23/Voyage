import Foundation
import Combine

enum VoyagePhase: Equatable {
    case idle
    case sailing
    case anchored
    case arrived
    case stormed
}

/// Drives a single focus session: starts a countdown toward a destination,
/// tracks progress for the boat animation, and can be interrupted by a
/// "storm" (the equivalent of leaving the app / breaking focus). Voyages
/// longer than an hour can instead be anchored — paused safely, and
/// restored automatically the next time the app launches.
@MainActor
final class VoyageSession: ObservableObject {
    @Published private(set) var phase: VoyagePhase = .idle
    @Published private(set) var destination: Destination?
    @Published private(set) var progress: Double = 0
    @Published private(set) var remainingSeconds: Int = 0

    private(set) var boat: Boat = Boat.fleet[0]
    private(set) var intention: String?

    private var startDate: Date?
    private var durationSeconds: Double = 0
    private var timer: Timer?

    private let anchorKey = "boatfocus.anchoredVoyage"

    init() {
        restoreAnchoredVoyageIfNeeded()
    }

    var canAnchor: Bool {
        phase == .sailing && (destination?.canBeAnchored ?? false)
    }

    func begin(destination: Destination, boat: Boat, intention: String? = nil) {
        self.destination = destination
        self.boat = boat
        self.intention = intention
        self.durationSeconds = Double(destination.minutes * 60)
        self.startDate = Date()
        self.progress = 0
        self.remainingSeconds = destination.minutes * 60
        self.phase = .sailing
        startTimer()
    }

    /// Pauses the voyage. Safe to background or fully quit the app while
    /// anchored — progress is persisted and restored on next launch.
    func anchor() {
        guard phase == .sailing, let destination else { return }
        phase = .anchored
        stopTimer()
        persistAnchoredVoyage(
            destinationId: destination.id,
            boatId: boat.id,
            remainingSeconds: remainingSeconds,
            intention: intention
        )
    }

    /// Resumes an anchored voyage from wherever it left off.
    func weighAnchor() {
        guard phase == .anchored else { return }
        let elapsed = durationSeconds - Double(remainingSeconds)
        startDate = Date().addingTimeInterval(-elapsed)
        phase = .sailing
        startTimer()
        clearPersistedAnchoredVoyage()
    }

    func hitStorm() {
        guard phase == .sailing || phase == .anchored else { return }
        phase = .stormed
        stopTimer()
        clearPersistedAnchoredVoyage()
    }

    func reset() {
        phase = .idle
        destination = nil
        intention = nil
        progress = 0
        remainingSeconds = 0
        startDate = nil
        stopTimer()
        clearPersistedAnchoredVoyage()
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.tick()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard phase == .sailing, let startDate else { return }
        let elapsed = min(Date().timeIntervalSince(startDate), durationSeconds)
        progress = durationSeconds > 0 ? elapsed / durationSeconds : 1
        remainingSeconds = max(0, Int((durationSeconds - elapsed).rounded()))
        if elapsed >= durationSeconds {
            phase = .arrived
            stopTimer()
            clearPersistedAnchoredVoyage()
        }
    }

    // MARK: - Anchored voyage persistence

    private struct AnchoredVoyageSnapshot: Codable {
        let destinationId: String
        let boatId: String
        let remainingSeconds: Int
        let intention: String?
    }

    private func persistAnchoredVoyage(destinationId: String, boatId: String, remainingSeconds: Int, intention: String?) {
        let snapshot = AnchoredVoyageSnapshot(
            destinationId: destinationId,
            boatId: boatId,
            remainingSeconds: remainingSeconds,
            intention: intention
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: anchorKey)
        }
    }

    private func clearPersistedAnchoredVoyage() {
        UserDefaults.standard.removeObject(forKey: anchorKey)
    }

    private func restoreAnchoredVoyageIfNeeded() {
        guard
            let data = UserDefaults.standard.data(forKey: anchorKey),
            let snapshot = try? JSONDecoder().decode(AnchoredVoyageSnapshot.self, from: data),
            let restoredDestination = Destination.all.first(where: { $0.id == snapshot.destinationId }),
            let restoredBoat = Boat.fleet.first(where: { $0.id == snapshot.boatId })
        else {
            return
        }

        destination = restoredDestination
        boat = restoredBoat
        intention = snapshot.intention
        durationSeconds = Double(restoredDestination.minutes * 60)
        remainingSeconds = max(0, min(snapshot.remainingSeconds, restoredDestination.minutes * 60))
        progress = durationSeconds > 0 ? 1 - (Double(remainingSeconds) / durationSeconds) : 1
        phase = .anchored
    }
}
