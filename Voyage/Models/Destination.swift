import Foundation

/// A fictional destination out on the water. Duration drives distance,
/// the same way flight-themed focus apps pair session length with a route.
struct Destination: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let distanceNM: Int
    let minutes: Int

    /// Destinations longer than 60 minutes can be anchored — the voyage
    /// pauses and can be resumed later instead of stormed by leaving the app.
    var canBeAnchored: Bool { minutes > 60 }

    static let all: [Destination] = [
        Destination(id: "driftwood", name: "Driftwood Cove", distanceNM: 12, minutes: 15),
        Destination(id: "gullrock", name: "Gull Rock", distanceNM: 22, minutes: 25),
        Destination(id: "meridian", name: "Isle of Meridian", distanceNM: 40, minutes: 45),
        Destination(id: "solitude", name: "Port Solitude", distanceNM: 55, minutes: 60),
        Destination(id: "farhaven", name: "Far Haven", distanceNM: 85, minutes: 90),
        Destination(id: "horizonline", name: "The Horizon Line", distanceNM: 120, minutes: 120),
        Destination(id: "windward", name: "Windward Strait", distanceNM: 140, minutes: 150),
        Destination(id: "longreach", name: "The Long Reach", distanceNM: 170, minutes: 180),
        Destination(id: "tradewind", name: "Trade Wind Route", distanceNM: 220, minutes: 240),
        Destination(id: "farmeridian", name: "The Far Meridian", distanceNM: 275, minutes: 300),
        Destination(id: "worldsend", name: "World's End Passage", distanceNM: 430, minutes: 480)
    ]
}
