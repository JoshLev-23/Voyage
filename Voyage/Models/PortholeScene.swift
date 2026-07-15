import Foundation

/// Which visual treatment PortholeView renders.
enum PortholeSceneKind: String, Codable {
    case nightWatch, goldenHour, stormWatch, auroraNights
}

/// A porthole "view" the captain can look out on while sailing. Unlocks
/// alongside the fleet, using the same voyage-count hook as Boat.
struct PortholeScene: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let kind: PortholeSceneKind
    let tagline: String
    let voyagesRequired: Int

    static let all: [PortholeScene] = [
        PortholeScene(id: "night", name: "Night Watch", kind: .nightWatch,
                      tagline: "Stars, a calm moon, and dark water.", voyagesRequired: 0),
        PortholeScene(id: "golden", name: "Golden Hour", kind: .goldenHour,
                      tagline: "Sunset light over open water.", voyagesRequired: 5),
        PortholeScene(id: "storm", name: "Storm Watch", kind: .stormWatch,
                      tagline: "Rolling swells and distant lightning.", voyagesRequired: 20),
        PortholeScene(id: "aurora", name: "Aurora Nights", kind: .auroraNights,
                      tagline: "Lights dancing over calm seas.", voyagesRequired: 40)
    ]
}
