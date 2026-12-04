package app.megumi.bridge

import kotlinx.serialization.Serializable
import kotlinx.serialization.SerialName

/**
 * Megumi macOS bridge contract, version 1 (D3; ARCHITECTURE.md section 3; ADR-0002).
 *
 * Transport-agnostic DTOs exchanged as JSON between the macOS app (SwiftUI/AppKit)
 * and the embedded Kotlin/JVM core over localhost. `macos/MegumiBridgeKit` mirrors
 * this contract in Swift; any change here requires a matching, tested change there
 * and a protocol-version bump. The tests in this module run on all three CI
 * runners (ubuntu-24.04, macos-15-intel, macos-15) as the standing compile-and-run
 * gate for the JVM core.
 */
const val BRIDGE_PROTOCOL_VERSION: Int = 1

/** Requests sent from the macOS UI to the Kotlin/JVM core. */
@Serializable
sealed interface BridgeRequest {

    /** Liveness handshake. Reply: [BridgeResponse.Pong]. */
    @Serializable
    @SerialName("ping")
    data object Ping : BridgeRequest

    /** Request a summary of the local library. Reply: [BridgeResponse.LibrarySummary]. */
    @Serializable
    @SerialName("library.summary")
    data object GetLibrarySummary : BridgeRequest
}

/** Responses returned by the Kotlin/JVM core to the macOS UI. */
@Serializable
sealed interface BridgeResponse {

    /** Reply to [BridgeRequest.Ping]; reports the contract version the core speaks. */
    @Serializable
    @SerialName("pong")
    data class Pong(
        val protocolVersion: Int = BRIDGE_PROTOCOL_VERSION,
    ) : BridgeResponse

    /** Reply to any request the core rejects. */
    @Serializable
    @SerialName("error")
    data class Error(
        val code: BridgeErrorCode,
        val message: String,
    ) : BridgeResponse

    /** Reply to [BridgeRequest.GetLibrarySummary]. */
    @Serializable
    @SerialName("library.summary")
    data class LibrarySummary(
        val entryCount: Int,
        val unreadCount: Int,
        val startedCount: Int,
    ) : BridgeResponse
}

/** Machine-readable failure codes carried by [BridgeResponse.Error]. */
@Serializable
enum class BridgeErrorCode {
    UNSUPPORTED_REQUEST,
    INVALID_PAYLOAD,
    INTERNAL,
}
