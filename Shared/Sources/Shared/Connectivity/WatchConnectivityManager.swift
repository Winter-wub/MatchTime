import Foundation
import WatchConnectivity

/// Message types for WatchConnectivity communication
public enum WatchMessageType: String, Sendable {
    case matchCompleted = "matchCompleted"
    case matchDeleted = "matchDeleted"
    case requestHistory = "requestHistory"
    case historyResponse = "historyResponse"
}

/// Manager for iOS ↔ watchOS communication via WatchConnectivity
@MainActor @Observable
public final class WatchConnectivityManager: NSObject, @unchecked Sendable {
    public static let shared = WatchConnectivityManager()

    // MARK: - State

    public private(set) var isSupported = false
    public private(set) var isReachable = false
    public private(set) var activationState: WCSessionActivationState = .notActivated

    #if os(iOS)
    public private(set) var isPaired = false
    public private(set) var isWatchAppInstalled = false
    #endif

    // MARK: - Callbacks

    /// Called when a match is received from the other device
    public var onMatchReceived: ((PersistedMatchDTO) -> Void)?

    /// Called when a match deletion is received from the other device
    public var onMatchDeleted: ((UUID) -> Void)?

    /// Called when history is requested - should return all matches
    public var onHistoryRequested: (() -> [PersistedMatchDTO])?

    /// Called when history response is received
    public var onHistoryReceived: (([PersistedMatchDTO]) -> Void)?

    // MARK: - Private

    private var session: WCSession?
    private var pendingTransfers: [[String: Any]] = []

    // MARK: - Init

    private override init() {
        super.init()
        isSupported = WCSession.isSupported()
    }

    // MARK: - Public Methods

    /// Activate the WatchConnectivity session
    public func activate() {
        guard isSupported else {
            print("[WatchConnectivity] Not supported on this device")
            return
        }

        session = WCSession.default
        session?.delegate = self
        session?.activate()
        print("[WatchConnectivity] Activating session...")
    }

    /// Send a completed match to the other device
    public func sendMatch(_ match: PersistedMatchDTO) {
        let message: [String: Any] = [
            "type": WatchMessageType.matchCompleted.rawValue,
            "match": match.toDictionary()
        ]
        sendMessage(message)
    }

    /// Notify the other device that a match was deleted
    public func sendMatchDeleted(id: UUID) {
        let message: [String: Any] = [
            "type": WatchMessageType.matchDeleted.rawValue,
            "matchId": id.uuidString
        ]
        sendMessage(message)
    }

    /// Request full match history from the other device
    public func requestHistory() {
        let message: [String: Any] = [
            "type": WatchMessageType.requestHistory.rawValue
        ]
        sendMessage(message)
    }

    // MARK: - Private Methods

    private func sendMessage(_ message: [String: Any]) {
        guard let session, session.activationState == .activated else {
            print("[WatchConnectivity] Session not activated, queueing message")
            pendingTransfers.append(message)
            return
        }

        #if os(iOS)
        guard session.isWatchAppInstalled else {
            print("[WatchConnectivity] Watch app not installed")
            return
        }
        #endif

        // Try sendMessage for immediate delivery if reachable
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil) { error in
                print("[WatchConnectivity] sendMessage error: \(error.localizedDescription)")
                // Fall back to transferUserInfo for background delivery
                session.transferUserInfo(message)
            }
        } else {
            // Use transferUserInfo for background delivery
            session.transferUserInfo(message)
            print("[WatchConnectivity] Queued via transferUserInfo (not reachable)")
        }
    }

    private func flushPendingTransfers() {
        guard !pendingTransfers.isEmpty else { return }
        print("[WatchConnectivity] Flushing \(pendingTransfers.count) pending transfers")

        let transfers = pendingTransfers
        pendingTransfers.removeAll()

        for message in transfers {
            sendMessage(message)
        }
    }

    /// Process received JSON data (Sendable-safe)
    private func processReceivedData(_ data: Data) {
        guard let message = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            print("[WatchConnectivity] Failed to deserialize message")
            return
        }

        guard let typeString = message["type"] as? String,
              let type = WatchMessageType(rawValue: typeString) else {
            print("[WatchConnectivity] Unknown message type")
            return
        }

        switch type {
        case .matchCompleted:
            if let matchDict = message["match"] as? [String: Any],
               let dto = PersistedMatchDTO(from: matchDict) {
                print("[WatchConnectivity] Received match: \(dto.id)")
                onMatchReceived?(dto)
            }

        case .matchDeleted:
            if let idString = message["matchId"] as? String,
               let id = UUID(uuidString: idString) {
                print("[WatchConnectivity] Received delete: \(id)")
                onMatchDeleted?(id)
            }

        case .requestHistory:
            print("[WatchConnectivity] History requested")
            if let matches = onHistoryRequested?() {
                sendHistoryResponse(matches)
            }

        case .historyResponse:
            if let matchesArray = message["matches"] as? [[String: Any]] {
                let matches = matchesArray.compactMap { PersistedMatchDTO(from: $0) }
                print("[WatchConnectivity] Received history: \(matches.count) matches")
                onHistoryReceived?(matches)
            }
        }
    }

    private func sendHistoryResponse(_ matches: [PersistedMatchDTO]) {
        let message: [String: Any] = [
            "type": WatchMessageType.historyResponse.rawValue,
            "matches": matches.map { $0.toDictionary() }
        ]
        sendMessage(message)
    }
}

// MARK: - WCSessionDelegate

extension WatchConnectivityManager: WCSessionDelegate {
    nonisolated public func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        // Capture values before Task to avoid Sendable issues
        let isReachable = session.isReachable
        #if os(iOS)
        let isPaired = session.isPaired
        let isWatchAppInstalled = session.isWatchAppInstalled
        #endif
        let errorMessage = error?.localizedDescription

        Task { @MainActor in
            self.activationState = activationState
            self.isReachable = isReachable

            #if os(iOS)
            self.isPaired = isPaired
            self.isWatchAppInstalled = isWatchAppInstalled
            #endif

            if let errorMessage {
                print("[WatchConnectivity] Activation error: \(errorMessage)")
            } else {
                print("[WatchConnectivity] Activated: \(activationState.rawValue)")
                self.flushPendingTransfers()

                // Request history on activation
                if activationState == .activated {
                    self.requestHistory()
                }
            }
        }
    }

    #if os(iOS)
    nonisolated public func sessionDidBecomeInactive(_ session: WCSession) {
        print("[WatchConnectivity] Session became inactive")
    }

    nonisolated public func sessionDidDeactivate(_ session: WCSession) {
        print("[WatchConnectivity] Session deactivated, reactivating...")
        session.activate()
    }

    nonisolated public func sessionWatchStateDidChange(_ session: WCSession) {
        // Capture values before Task
        let isPaired = session.isPaired
        let isWatchAppInstalled = session.isWatchAppInstalled

        Task { @MainActor in
            self.isPaired = isPaired
            self.isWatchAppInstalled = isWatchAppInstalled
            print("[WatchConnectivity] Watch state changed - paired: \(isPaired), installed: \(isWatchAppInstalled)")
        }
    }
    #endif

    nonisolated public func sessionReachabilityDidChange(_ session: WCSession) {
        // Capture value before Task
        let isReachable = session.isReachable

        Task { @MainActor in
            self.isReachable = isReachable
            print("[WatchConnectivity] Reachability changed: \(isReachable)")

            if isReachable {
                self.flushPendingTransfers()
            }
        }
    }

    // Receive immediate messages
    nonisolated public func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any]
    ) {
        // Serialize to JSON Data to safely pass across actors
        if let jsonData = try? JSONSerialization.data(withJSONObject: message) {
            Task { @MainActor in
                self.processReceivedData(jsonData)
            }
        }
    }

    nonisolated public func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any],
        replyHandler: @escaping ([String: Any]) -> Void
    ) {
        // Serialize to JSON Data to safely pass across actors
        if let jsonData = try? JSONSerialization.data(withJSONObject: message) {
            Task { @MainActor in
                self.processReceivedData(jsonData)
            }
        }
        replyHandler([:])
    }

    // Receive background transfers
    nonisolated public func session(
        _ session: WCSession,
        didReceiveUserInfo userInfo: [String: Any]
    ) {
        // Serialize to JSON Data to safely pass across actors
        if let jsonData = try? JSONSerialization.data(withJSONObject: userInfo) {
            Task { @MainActor in
                self.processReceivedData(jsonData)
            }
        }
    }
}
