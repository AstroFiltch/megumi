import Foundation

/// Swift mirror of the Megumi macOS bridge contract, version 1
/// (`core/bridge`, Kotlin; D3; ADR-0002).
///
/// Both sides exchange JSON over localhost between the macOS app
/// (SwiftUI/AppKit) and the embedded Kotlin/JVM core. This file must stay in
/// lockstep with `core/bridge/src/main/kotlin/app/megumi/bridge/BridgeContract.kt`;
/// any change requires a matching, tested Kotlin change and a protocol-version
/// bump on both sides.

public enum BridgeProtocol {
    /// Must equal `BRIDGE_PROTOCOL_VERSION` in `core/bridge`.
    public static let version = 1
}

/// Wire value of the `type` discriminator on requests.
public enum BridgeRequestKind: String, Codable, Sendable {
    case ping
    case librarySummary = "library.summary"
}

/// Wire value of the `type` discriminator on responses.
public enum BridgeResponseKind: String, Codable, Sendable {
    case pong
    case error
    case librarySummary = "library.summary"
}

/// Machine-readable failure codes (`BridgeErrorCode` in Kotlin).
public enum BridgeErrorCode: String, Codable, Sendable {
    case unsupportedRequest = "UNSUPPORTED_REQUEST"
    case invalidPayload = "INVALID_PAYLOAD"
    case internalError = "INTERNAL"
}

/// Mirror of the Kotlin `BridgeRequest` sealed hierarchy (no payloads in v1).
public struct BridgeRequest: Codable, Equatable, Sendable {
    public var type: BridgeRequestKind

    public init(type: BridgeRequestKind) {
        self.type = type
    }

    public static let ping = BridgeRequest(type: .ping)
    public static let getLibrarySummary = BridgeRequest(type: .librarySummary)
}

/// Mirror of the Kotlin `BridgeResponse` sealed hierarchy, flattened into one
/// payload struct. Kotlin emits only the fields relevant to each `type`, and
/// synthesized `Codable` encoding omits `nil` fields, so wire shapes match the
/// Kotlin encodings exactly.
public struct BridgeResponse: Codable, Equatable, Sendable {
    public var type: BridgeResponseKind
    public var protocolVersion: Int?
    public var code: BridgeErrorCode?
    public var message: String?
    public var entryCount: Int?
    public var unreadCount: Int?
    public var startedCount: Int?

    public init(
        type: BridgeResponseKind,
        protocolVersion: Int? = nil,
        code: BridgeErrorCode? = nil,
        message: String? = nil,
        entryCount: Int? = nil,
        unreadCount: Int? = nil,
        startedCount: Int? = nil
    ) {
        self.type = type
        self.protocolVersion = protocolVersion
        self.code = code
        self.message = message
        self.entryCount = entryCount
        self.unreadCount = unreadCount
        self.startedCount = startedCount
    }

    public static func pong(protocolVersion: Int = BridgeProtocol.version) -> BridgeResponse {
        BridgeResponse(type: .pong, protocolVersion: protocolVersion)
    }

    public static func error(code: BridgeErrorCode, message: String) -> BridgeResponse {
        BridgeResponse(type: .error, code: code, message: message)
    }

    public static func librarySummary(
        entryCount: Int,
        unreadCount: Int,
        startedCount: Int
    ) -> BridgeResponse {
        BridgeResponse(
            type: .librarySummary,
            entryCount: entryCount,
            unreadCount: unreadCount,
            startedCount: startedCount
        )
    }
}
