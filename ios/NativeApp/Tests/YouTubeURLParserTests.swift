import XCTest
@testable import MyLifeOSNativeApp

final class YouTubeURLParserTests: XCTestCase {
    func testParsesWatchURL() {
        XCTAssertEqual(YouTubeURLParser.videoID(from: "https://www.youtube.com/watch?v=abcdefghijk"), "abcdefghijk")
    }

    func testParsesShortURL() {
        XCTAssertEqual(YouTubeURLParser.videoID(from: "https://youtu.be/abcdefghijk"), "abcdefghijk")
    }

    func testParsesShortsURL() {
        XCTAssertEqual(YouTubeURLParser.videoID(from: "https://www.youtube.com/shorts/abcdefghijk"), "abcdefghijk")
    }

    func testRejectsUntrustedHostAndMalformedID() {
        XCTAssertNil(YouTubeURLParser.videoID(from: "https://example.com/watch?v=abcdefghijk"))
        XCTAssertNil(YouTubeURLParser.videoID(from: "https://youtube.com/watch?v=too-short"))
    }
}
