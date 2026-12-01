package app.megumi.bridge

import io.kotest.matchers.shouldBe
import kotlinx.serialization.json.Json
import org.junit.jupiter.api.Test

class BridgeContractTest {

    private val json = Json {
        encodeDefaults = true
        ignoreUnknownKeys = false
    }

    @Test
    fun `protocol version is pinned at 1`() {
        BRIDGE_PROTOCOL_VERSION shouldBe 1
    }

    @Test
    fun `ping encodes with its discriminator and round-trips`() {
        val encoded = json.encodeToString<BridgeRequest>(BridgeRequest.Ping)
        encoded shouldBe """{"type":"ping"}"""
        json.decodeFromString<BridgeRequest>(encoded) shouldBe BridgeRequest.Ping
    }

    @Test
    fun `library summary request encodes with its discriminator`() {
        val encoded = json.encodeToString<BridgeRequest>(BridgeRequest.GetLibrarySummary)
        encoded shouldBe """{"type":"library.summary"}"""
        json.decodeFromString<BridgeRequest>(encoded) shouldBe BridgeRequest.GetLibrarySummary
    }

    @Test
    fun `pong carries the protocol version and round-trips`() {
        val encoded = json.encodeToString<BridgeResponse>(BridgeResponse.Pong())
        encoded shouldBe """{"type":"pong","protocolVersion":1}"""
        json.decodeFromString<BridgeResponse>(encoded) shouldBe BridgeResponse.Pong()
    }

    @Test
    fun `library summary round-trips`() {
        val summary = BridgeResponse.LibrarySummary(
            entryCount = 128,
            unreadCount = 12,
            startedCount = 4,
        )
        val decoded = json.decodeFromString<BridgeResponse>(
            json.encodeToString<BridgeResponse>(summary),
        )
        decoded shouldBe summary
    }

    @Test
    fun `error carries its code and message and round-trips`() {
        val error = BridgeResponse.Error(
            code = BridgeErrorCode.UNSUPPORTED_REQUEST,
            message = "request kind not supported by this core build",
        )
        val encoded = json.encodeToString<BridgeResponse>(error)
        encoded shouldBe
            """{"type":"error","code":"UNSUPPORTED_REQUEST",""" +
            """"message":"request kind not supported by this core build"}"""
        json.decodeFromString<BridgeResponse>(encoded) shouldBe error
    }

    @Test
    fun `unknown request discriminator is rejected`() {
        val failure = runCatching {
            json.decodeFromString<BridgeRequest>("""{"type":"time.travel"}""")
        }
        failure.isFailure shouldBe true
    }
}
