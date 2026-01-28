import Foundation

/// Supported sport types for score tracking
public enum SportType: String, Codable, CaseIterable, Sendable, Identifiable {
    case badminton = "Badminton"
    case pickleball = "Pickleball"

    public var id: String { rawValue }

    public var displayName: String { rawValue }

    /// System image name for the sport
    public var iconName: String {
        switch self {
        case .badminton:
            return "figure.badminton"
        case .pickleball:
            return "figure.pickleball"
        }
    }
}
