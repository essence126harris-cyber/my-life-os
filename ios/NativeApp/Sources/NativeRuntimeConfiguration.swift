import Foundation

/// Safe defaults for the native development shell.
///
/// A backend URL is intentionally absent. Do not add the production origin here.
enum NativeRuntimeConfiguration {
    static let backendBaseURL: URL? = nil

    static var canAccessBackend: Bool {
        backendBaseURL != nil
    }
}
