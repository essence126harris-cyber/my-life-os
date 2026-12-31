import Foundation

/// Non-secret development configuration supplied through the app's Info.plist.
/// Only a Supabase project URL and publishable key belong in the client.
enum NativeRuntimeConfiguration {
    static let supabaseURL = validatedProjectURL(
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String
    )

    static let supabasePublishableKey = validatedPublishableKey(
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_PUBLISHABLE_KEY") as? String
    )

    static func validatedProjectURL(_ raw: String?) -> URL? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty, !raw.contains("$("),
              let url = URL(string: raw),
              url.scheme == "https", url.host != nil else { return nil }
        return url
    }

    static func validatedPublishableKey(_ raw: String?) -> String? {
        guard let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty, !value.contains("$(") else { return nil }
        return value
    }

    static var canAccessBackend: Bool {
        supabaseURL != nil && supabasePublishableKey != nil
    }
}
