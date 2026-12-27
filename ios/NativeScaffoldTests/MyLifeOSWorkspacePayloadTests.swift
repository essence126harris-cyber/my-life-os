import XCTest
@testable import MyLifeOSNative

final class MyLifeOSWorkspacePayloadTests: XCTestCase {
    func testDecodesAndReencodesSourceAuditedWorkspaceFields() throws {
        let json = """
        {
          "tasks": [{"id":"task-1","title":"Synthetic task","done":false}],
          "bills": [{"id":"bill-1","name":"Rent","amount":722,"due":"25","paid":false}],
          "photos": [{"id":"photo-1","path":"scrapbook/test/photo.jpg","url":"https://example.invalid/signed","caption":"Fixture"}],
          "tradingJournal": [{"id":"trade-1","instrument":"MNQ","pnl":125.5}],
          "updatedAt": 1766793600
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)
        XCTAssertTrue(decoded.fields.keys.contains("tasks"))
        XCTAssertTrue(decoded.fields.keys.contains("bills"))
        XCTAssertTrue(decoded.fields.keys.contains("photos"))
        XCTAssertTrue(decoded.fields.keys.contains("tradingJournal"))

        let encoded = try JSONEncoder().encode(decoded)
        let roundTripped = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: encoded)
        XCTAssertEqual(decoded, roundTripped)
    }

    func testPreservesUnknownFieldsWithoutNormalizingThem() throws {
        let json = #"{"futureFeature":{"enabled":true,"labels":["alpha","beta"]},"legacyOptional":null}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)

        XCTAssertEqual(decoded.unrecognizedKeys, ["futureFeature", "legacyOptional"])
        XCTAssertEqual(decoded.missingAuditedKeys, MyLifeOSWorkspacePayload.sourceAuditedKeys)

        let encoded = try JSONEncoder().encode(decoded)
        let roundTripped = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: encoded)
        XCTAssertEqual(decoded, roundTripped)
        XCTAssertEqual(roundTripped.unrecognizedKeys, ["futureFeature", "legacyOptional"])
    }

    func testHandlesLegacyPayloadWithMissingOptionalFields() throws {
        let json = #"{"tasks":[],"updatedAt":42}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)

        XCTAssertEqual(decoded.fields.count, 2)
        XCTAssertTrue(decoded.missingAuditedKeys.contains("bills"))
        XCTAssertTrue(decoded.missingAuditedKeys.contains("photos"))
    }
}
