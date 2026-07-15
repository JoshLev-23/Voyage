import Foundation

/// Which hand-drawn silhouette (see BoatIconView) represents this boat.
enum BoatIconKind: String, Codable {
    case dinghy, sailboat, trawler, yacht, cargo, liner
}

/// A boat in the player's fleet. Boats unlock as the captain logs more
/// completed voyages, mirroring how "Fly into Focus"-style apps unlock
/// aircraft — here it's ships instead.
struct Boat: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let icon: BoatIconKind
    let tagline: String
    let voyagesRequired: Int

    static let fleet: [Boat] = [
        Boat(id: "dinghy", name: "Little Dinghy", icon: .dinghy,
             tagline: "Every captain starts somewhere.", voyagesRequired: 0),
        Boat(id: "sailboat", name: "Wind Runner", icon: .sailboat,
             tagline: "Catches a breeze and doesn't let go.", voyagesRequired: 3),
        Boat(id: "trawler", name: "Salty Trawler", icon: .trawler,
             tagline: "Built for the long haul.", voyagesRequired: 7),
        Boat(id: "yacht", name: "Meridian Yacht", icon: .yacht,
             tagline: "Focus, but make it luxurious.", voyagesRequired: 15),
        Boat(id: "cargo", name: "Iron Freighter", icon: .cargo,
             tagline: "Hauls deep work across oceans.", voyagesRequired: 30),
        Boat(id: "liner", name: "The Horizon Liner", icon: .liner,
             tagline: "The captain's crowning achievement.", voyagesRequired: 50)
    ]
}
