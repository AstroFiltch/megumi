import XCTest

@testable import MegumiBridgeKit

final class BridgeContractTests: XCTestCase {
    private let decoder = JSONDecoder()
    private let encoder: JSONEncoder = {
        var encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    func testProtocolVersionMatchesKotlinContract() {
        XCTAssertEqual(BridgeProtocol.version, 1, "must equal BRIDGE_PROTOCOL_VERSION in core/bridge")
    }

    func testDecodePongFromKotlinFixture() throws {
        let data = Data(#"{"type":"pong","protocolVersion":1}"#.utf8)
        let response = try decoder.decode(BridgeResponse.self, from: data)
        XCTAssertEqual(response, .pong(protocolVersion: 1))
        XCTAssertEqual(response.protocolVersion, BridgeProtocol.version)
    }

    func testEncodePongMatchesKotlinShape() throws {
        let data = try encoder.encode(BridgeResponse.pong())
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(object["type"] as? String, "pong")
        XCTAssertEqual(object["protocolVersion"] as? Int, 1)
        XCTAssertEqual(object.count, 2)
    }

    func testDecodeLibrarySummaryFromKotlinFixture() throws {
        let data = Data(
            #"{"entryCount":128,"startedCount":4,"type":"library.summary","unreadCount":12}"#.utf8
        )
        let response = try decoder.decode(BridgeResponse.self, from: data)
        XCTAssertEqual(
            response,
            .librarySummary(entryCount: 128, unreadCount: 12, startedCount: 4)
        )
    }

    func testEncodeLibrarySummaryMatchesKotlinShape() throws {
        let summary = BridgeResponse.librarySummary(entryCount: 128, unreadCount: 12, startedCount: 4)
        let data = try encoder.encode(summary)
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(object["type"] as? String, "library.summary")
        XCTAssertEqual(object["entryCount"] as? Int, 128)
        XCTAssertEqual(object["unreadCount"] as? Int, 12)
        XCTAssertEqual(object["startedCount"] as? Int, 4)
        XCTAssertEqual(object.count, 4)
    }

    func testDecodeErrorFromKotlinFixture() throws {
        let data = Data(
            #"{"code":"UNSUPPORTED_REQUEST","message":"request kind not supported by this core build","type":"error"}"
            .utf8
        )
        let response = try decoder.decode(BridgeResponse.self, from: data)
        XCTAssertEqual(
            response,
            .error(code: .unsupportedRequest, message: "request kind not supported by this core build")
        )
    }

    func testEncodeErrorMatchesKotlinShape() throws {
        let error = BridgeResponse.error(
            code: .unsupportedRequest,
            message: "request kind not supported by this core build"
        )
        let data = try encoder.encode(error)
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(object["type"] as? String, "error")
        XCTAssertEqual(object["code"] as? String, "UNSUPPORTED_REQUEST")
        XCTAssertEqual(object["message"] as? String, "request kind not supported by this core build")
        XCTAssertEqual(object.count, 3)
    }

    func testRequestEncodesWithDiscriminator() throws {
        let pingData = try encoder.encode(BridgeRequest.ping)
        XCTAssertEqual(String(data: pingData, encoding: .utf8), #"{"type":"ping"}"#)

        let summaryData = try encoder.encode(BridgeRequest.getLibrarySummary)
        XCTAssertEqual(String(data: summaryData, encoding: .utf8), #"{"type":"library.summary"}"#)
    }
}
