import Foundation
import Combine
import SwiftUI

/// App-wide persisted state: the voyage logbook, fleet unlocks, and the
/// currently selected boat. Backed by UserDefaults for a lightweight,
/// dependency-free starter project.
@MainActor
final class Store: ObservableObject {
    @Published private(set) var voyages: [Voyage] = []
    @Published var selectedBoatID: String
    @Published var selectedSceneID: String
    @Published private(set) var profile: UserProfile?
    @Published var hasSeenWalkthrough: Bool {
        didSet { UserDefaults.standard.set(hasSeenWalkthrough, forKey: walkthroughKey) }
    }

    private let voyagesKey = "boatfocus.voyages"
    private let selectedBoatKey = "boatfocus.selectedBoat"
    private let selectedSceneKey = "boatfocus.selectedScene"
    private let profileKey = "boatfocus.profile"
    private let walkthroughKey = "boatfocus.hasSeenWalkthrough"

    init() {
        if let data = UserDefaults.standard.data(forKey: voyagesKey),
           let decoded = try? JSONDecoder().decode([Voyage].self, from: data) {
            voyages = decoded
        }
        selectedBoatID = UserDefaults.standard.string(forKey: selectedBoatKey) ?? Boat.fleet[0].id
        selectedSceneID = UserDefaults.standard.string(forKey: selectedSceneKey) ?? PortholeScene.all[0].id
        hasSeenWalkthrough = UserDefaults.standard.bool(forKey: walkthroughKey)
        if let data = UserDefaults.standard.data(forKey: profileKey),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = decoded
        }
    }

    var hasCompletedOnboarding: Bool { profile != nil }

    func completeOnboarding(name: String) {
        let newProfile = UserProfile(name: name.trimmingCharacters(in: .whitespacesAndNewlines))
        profile = newProfile
        if let data = try? JSONEncoder().encode(newProfile) {
            UserDefaults.standard.set(data, forKey: profileKey)
        }
    }

    var unlockedScenes: [PortholeScene] {
        PortholeScene.all.filter { $0.voyagesRequired <= completedVoyagesCount }
    }

    var selectedScene: PortholeScene {
        PortholeScene.all.first { $0.id == selectedSceneID } ?? PortholeScene.all[0]
    }

    func selectScene(_ scene: PortholeScene) {
        guard unlockedScenes.contains(where: { $0.id == scene.id }) else { return }
        selectedSceneID = scene.id
        UserDefaults.standard.set(selectedSceneID, forKey: selectedSceneKey)
    }

    var completedVoyagesCount: Int {
        voyages.filter { $0.outcome == .completed }.count
    }

    var totalDistanceSailed: Int {
        voyages.filter { $0.outcome == .completed }.reduce(0) { $0 + $1.distanceNM }
    }

    var unlockedBoats: [Boat] {
        Boat.fleet.filter { $0.voyagesRequired <= completedVoyagesCount }
    }

    var selectedBoat: Boat {
        Boat.fleet.first { $0.id == selectedBoatID } ?? Boat.fleet[0]
    }

    var currentStreak: Int {
        let calendar = Calendar.current
        let completedDays = Set(
            voyages.filter { $0.outcome == .completed }
                .map { calendar.startOfDay(for: $0.date) }
        )
        guard !completedDays.isEmpty else { return 0 }

        var streak = 0
        var day = calendar.startOfDay(for: Date())
        while completedDays.contains(day) {
            streak += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previousDay
        }
        return streak
    }

    func selectBoat(_ boat: Boat) {
        guard unlockedBoats.contains(where: { $0.id == boat.id }) else { return }
        selectedBoatID = boat.id
        UserDefaults.standard.set(selectedBoatID, forKey: selectedBoatKey)
    }

    func logVoyage(_ voyage: Voyage) {
        voyages.insert(voyage, at: 0)
        persistVoyages()
    }

    func deleteVoyage(_ voyage: Voyage) {
        voyages.removeAll { $0.id == voyage.id }
        persistVoyages()
    }

    func deleteVoyages(at offsets: IndexSet) {
        voyages.remove(atOffsets: offsets)
        persistVoyages()
    }

    func resetAllData() {
        voyages = []
        selectedBoatID = Boat.fleet[0].id
        selectedSceneID = PortholeScene.all[0].id
        UserDefaults.standard.removeObject(forKey: voyagesKey)
        UserDefaults.standard.removeObject(forKey: selectedBoatKey)
        UserDefaults.standard.removeObject(forKey: selectedSceneKey)
    }

    private func persistVoyages() {
        if let data = try? JSONEncoder().encode(voyages) {
            UserDefaults.standard.set(data, forKey: voyagesKey)
        }
    }
}
