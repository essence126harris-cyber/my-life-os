import XCTest
@testable import MyLifeOSNativeApp

final class NativeRuntimeConfigurationTests: XCTestCase {
    func testDevelopmentShellHasNoBackendConnectionConfigured() {
        XCTAssertNil(NativeRuntimeConfiguration.backendBaseURL)
        XCTAssertFalse(NativeRuntimeConfiguration.canAccessBackend)
    }
}
