import Foundation

/// A milestone the player can unlock by sailing. Unlock state and progress
/// are computed live from `Store` rather than persisted separately, so
/// there's nothing extra to keep in sync.
struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let systemImage: String
    let requirement: Int
    let currentValue: (Store) -> Int

    func isUnlocked(in store: Store) -> Bool {
        currentValue(store) >= requirement
    }

    static let all: [Achievement] = [
        Achievement(
            id: "first_voyage",
            title: "First Voyage",
            description: "Complete your first voyage.",
            systemImage: "flag.checkered.circle.fill",
            requirement: 1
        ) { $0.completedVoyagesCount },

        Achievement(
            id: "sea_legs",
            title: "Sea Legs",
            description: "Complete 5 voyages.",
            systemImage: "figure.walk.circle.fill",
            requirement: 5
        ) { $0.completedVoyagesCount },

        Achievement(
            id: "seasoned_sailor",
            title: "Seasoned Sailor",
            description: "Complete 15 voyages.",
            systemImage: "star.circle.fill",
            requirement: 15
        ) { $0.completedVoyagesCount },

        Achievement(
            id: "captains_legacy",
            title: "Captain's Legacy",
            description: "Complete 50 voyages.",
            systemImage: "crown.fill",
            requirement: 50
        ) { $0.completedVoyagesCount },

        Achievement(
            id: "100nm",
            title: "100 Nautical Miles",
            description: "Sail 100 nm in total.",
            systemImage: "ruler.fill",
            requirement: 100
        ) { $0.totalDistanceSailed },

        Achievement(
            id: "500nm",
            title: "500 Nautical Miles",
            description: "Sail 500 nm in total.",
            systemImage: "globe.americas.fill",
            requirement: 500
        ) { $0.totalDistanceSailed },

        Achievement(
            id: "streak3",
            title: "3-Day Streak",
            description: "Complete a voyage 3 days in a row.",
            systemImage: "flame.fill",
            requirement: 3
        ) { $0.currentStreak },

        Achievement(
            id: "streak7",
            title: "Weekly Sailor",
            description: "Complete a voyage 7 days in a row.",
            systemImage: "flame.circle.fill",
            requirement: 7
        ) { $0.currentStreak },

        Achievement(
            id: "full_fleet",
            title: "Full Fleet",
            description: "Unlock every boat.",
            systemImage: "sailboat.fill",
            requirement: Boat.fleet.count
        ) { $0.unlockedBoats.count }
    ]
}
