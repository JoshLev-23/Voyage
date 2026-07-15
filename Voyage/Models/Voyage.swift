import Foundation

enum VoyageOutcome: String, Codable {
    case completed
    case stormed
}

/// A logged record of a finished (or abandoned) focus session.
struct Voyage: Identifiable, Codable, Equatable {
    let id: UUID
    let destinationName: String
    let distanceNM: Int
    let plannedMinutes: Int
    let boatName: String
    let date: Date
    let outcome: VoyageOutcome
    var intention: String?
}
