import Foundation

/// Non-secret development configuration supplied through the app's Info.plist.
/// Only a Supabase project URL and publishable key belong in the client.
enum NativeRuntimeConfiguration {
    static let supabaseURL: URL? = {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              let url = URL(string: raw),
              url.scheme == "https",
              url.host != nil else { return nil }
        return url
    }()

    static let supabasePublishableKey: String? = {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_PUBLISHABLE_KEY") as? String,
              !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return value
    }()

    static var canAccessBackend: Bool {
        supabaseURL != nil && supabasePublishableKey != nil
    }
}
