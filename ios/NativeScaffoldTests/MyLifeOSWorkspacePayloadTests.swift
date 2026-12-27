import XCTest
@testable import MyLifeOSNative

final class MyLifeOSWorkspacePayloadTests: XCTestCase {
    func testRoundTripsEverySourceAuditedWorkspaceField() throws {
        // Synthetic fixture only. Never load or write a real user's workspace in tests.
        let fixture: [String: Any] = [
            "races": [["id": "race-1", "name": "5K"]],
            "savedRecipes": ["it-orzo"],
            "trips": [["id": "trip-1", "name": "Test trip"]],
            "travelPlaces": [["id": "place-1", "tripId": "trip-1"]],
            "pantry": ["rice"],
            "groceryItems": [["id": "grocery-1", "name": "Milk", "done": false]],
            "tasks": [["id": "task-1", "title": "Synthetic task", "done": false]],
            "habits": [["id": "habit-1", "title": "Walk", "streak": 2]],
            "notes": ["Keep this note"],
            "priorities": ["Priority one"],
            "water": 4,
            "savings": 125.5,
            "goal": 5000,
            "miles": 3.2,
            "zodiac": "Virgo",
            "bottom": true,
            "schedule": [["8:00 AM", "Focus"]],
            "bills": [["id": "bill-1", "name": "Rent", "amount": 722, "due": "25", "paid": false]],
            "weeklyMeals": [["id": "meal-1", "date": "2026-12-27", "slot": "Dinner", "recipeId": "it-orzo", "recipeName": "Orzo"]],
            "events": [["id": "event-1", "date": "2026-12-27", "time": "09:00", "title": "Review"]],
            "photos": [["id": "photo-1", "path": "scrapbook/test/photo.jpg", "url": "https://example.invalid/signed", "caption": "Fixture"]],
            "stickers": ["🌷"],
            "tarotJournal": [["date": "2026-12-27", "name": "The Star", "note": "Hope"]],
            "tradingJournal": [["id": "trade-1", "instrument": "MNQ", "pnl": 125.5]],
            "tradingVideos": [["id": "video-1", "url": "https://example.invalid/video", "title": "Lesson", "notes": "Fixture", "addedAt": "2026-12-27"]],
            "theme": "leopard-luxe",
            "layout": "balanced",
            "animalPrint": true,
            "widgets": [["id": "tasks", "title": "Tasks", "enabled": true, "wide": false]],
            "navOrder": ["today", "planner"],
            "hiddenNav": [],
            "updatedAt": 1766793600
        ]
        let json = try JSONSerialization.data(withJSONObject: fixture, options: [.sortedKeys])

        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)
        XCTAssertEqual(Set(decoded.fields.keys), MyLifeOSWorkspacePayload.sourceAuditedKeys)
        XCTAssertTrue(decoded.missingAuditedKeys.isEmpty)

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

    func testPreservesLargeIntegerValuesExactlyAndKeepsDecimalsNumeric() throws {
        let json = #"{"largeCounter":9007199254740993,"decimalAmount":125.5}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)

        XCTAssertEqual(decoded.fields["largeCounter"], .integer(9_007_199_254_740_993))
        XCTAssertEqual(decoded.fields["decimalAmount"], .number(125.5))

        let encoded = try JSONEncoder().encode(decoded)
        let encodedText = String(data: encoded, encoding: .utf8)!
        XCTAssertTrue(encodedText.contains("9007199254740993"))
        let roundTripped = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: encoded)
        XCTAssertEqual(decoded, roundTripped)
    }


    func testPreservesBooleanSignedIntegerAndNestedJSONTypes() throws {
        let json = #"{"enabled":true,"disabled":false,"zero":0,"negative":-42,"nested":{"items":[true,9007199254740993,null,"text"]}}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)

        XCTAssertEqual(decoded.fields["enabled"], .bool(true))
        XCTAssertEqual(decoded.fields["disabled"], .bool(false))
        XCTAssertEqual(decoded.fields["zero"], .integer(0))
        XCTAssertEqual(decoded.fields["negative"], .integer(-42))
        XCTAssertEqual(
            decoded.fields["nested"],
            .object([
                "items": .array([
                    .bool(true),
                    .integer(9_007_199_254_740_993),
                    .null,
                    .string("text")
                ])
            ])
        )

        let encoded = try JSONEncoder().encode(decoded)
        let roundTripped = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: encoded)
        XCTAssertEqual(decoded, roundTripped)
    }

    func testHandlesLegacyPayloadWithMissingOptionalFields() throws {
        let json = #"{"tasks":[],"updatedAt":42}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)

        XCTAssertEqual(decoded.fields.count, 2)
        XCTAssertTrue(decoded.missingAuditedKeys.contains("bills"))
        XCTAssertTrue(decoded.missingAuditedKeys.contains("photos"))
    }

    func testReviewListsEverySourceFieldAndShowsExactSourceValues() throws {
        let json = #"{ "tasks":[{"id":"t1"},{"id":"t2"}],"savings":125.5,"water":8,"theme":"leopard-luxe","futureFeature":{"enabled":true} }"#.data(using: .utf8)!
        let payload = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)
        let review = MyLifeOSWorkspaceImportReview(payload: payload)

        XCTAssertEqual(Set(review.fields.map(\.key)), MyLifeOSWorkspacePayload.sourceAuditedKeys.union(payload.unrecognizedKeys))
        XCTAssertEqual(review.fields.first(where: { $0.key == "tasks" })?.recordCount, 2)
        XCTAssertEqual(review.fields.first(where: { $0.key == "tasks" })?.kind, .collection)
        XCTAssertEqual(review.fields.first(where: { $0.key == "savings" })?.valueType, "Number")
        XCTAssertNil(review.fields.first(where: { $0.key == "savings" })?.recordCount)
        XCTAssertEqual(review.fields.first(where: { $0.key == "futureFeature" })?.kind, .unknown)
        XCTAssertTrue(review.fields.first(where: { $0.key == "futureFeature" })?.sourceJSON?.contains("enabled") == true)
        XCTAssertEqual(review.missingAuditedKeys, MyLifeOSWorkspacePayload.sourceAuditedKeys.subtracting(payload.fields.keys))
        XCTAssertEqual(payload.fields["savings"], .number(125.5))
    }

    func testImportReviewReportsLegacyCollectionsWithoutMutatingPayload() throws {
        let json = #"""
        {"tasks":[{"id":"t1"},{"id":"t2"}],"bills":[{"id":"b1"}],"savedRecipes":["recipe-1","recipe-2","recipe-3"],"groceryItems":[],"habits":[{"id":"h1"}],"futureWidget":{"enabled":true}}
        """#.data(using: .utf8)!
        let payload = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)
        let original = payload
        let review = MyLifeOSWorkspaceImportReview(payload: payload)

        XCTAssertEqual(review.fields.first(where: { $0.key == "tasks" })?.recordCount, 2)
        XCTAssertEqual(review.fields.first(where: { $0.key == "bills" })?.recordCount, 1)
        XCTAssertEqual(review.fields.first(where: { $0.key == "savedRecipes" })?.recordCount, 3)
        XCTAssertEqual(review.fields.first(where: { $0.key == "groceryItems" })?.recordCount, 0)
        XCTAssertEqual(review.fields.first(where: { $0.key == "groceryItems" })?.isPresent, true)
        XCTAssertEqual(review.fields.first(where: { $0.key == "trips" })?.isPresent, false)
        XCTAssertEqual(review.unrecognizedKeys, ["futureWidget"])
        XCTAssertEqual(payload, original, "Review must not mutate the source payload.")
    }

    func testImportReviewInventoriesEveryFieldAndDoesNotMiscountScalars() throws {
        let json = #"""
        {"tasks":[{"id":"t1"},{"id":"t2"}],"bills":[],"water":8,"savings":125.5,"goal":5000,"futureModule":{"enabled":true}}
        """#.data(using: .utf8)!
        let payload = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: json)
        let review = MyLifeOSWorkspaceImportReview(payload: payload)
        XCTAssertEqual(Set(review.fields.map(\.key)), MyLifeOSWorkspacePayload.sourceAuditedKeys.union(payload.unrecognizedKeys))
        XCTAssertEqual(review.fields.count, MyLifeOSWorkspacePayload.sourceAuditedKeys.union(payload.unrecognizedKeys).count)
        XCTAssertEqual(review.fields.first(where: { $0.key == "tasks" })?.valueType, "Array")
        XCTAssertEqual(review.fields.first(where: { $0.key == "tasks" })?.recordCount, 2)
        XCTAssertEqual(review.fields.first(where: { $0.key == "water" })?.valueType, "Integer")
        XCTAssertNil(review.fields.first(where: { $0.key == "water" })?.recordCount)
        XCTAssertEqual(review.fields.first(where: { $0.key == "tasks" })?.kind, .collection)
        XCTAssertEqual(review.fields.first(where: { $0.key == "bills" })?.recordCount, 0)
        XCTAssertEqual(review.unrecognizedKeys, ["futureModule"])
        XCTAssertEqual(payload.fields["futureModule"], .object(["enabled": .bool(true)]))
    }

}
