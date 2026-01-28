import Foundation

/// Number of players per side (singles or doubles)
public enum PlayerCount: String, Codable, CaseIterable, Sendable, Identifiable {
    case singles = "1v1"
    case doubles = "2v2"

    public var id: String { rawValue }

    public var displayName: String { rawValue }

    /// Whether this is a doubles match
    public var isDoubles: Bool {
        self == .doubles
    }

    /// Description for UI
    public var description: String {
        switch self {
        case .singles:
            return "Singles (1 vs 1)"
        case .doubles:
            return "Doubles (2 vs 2)"
        }
    }
}
