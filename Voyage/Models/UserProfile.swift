import Foundation

/// The captain's identity, collected once during onboarding. Stored
/// locally on-device only — see Store.swift for where it's persisted.
struct UserProfile: Codable, Equatable {
    var name: String
}
