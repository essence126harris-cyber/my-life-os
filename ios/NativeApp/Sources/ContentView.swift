import MyLifeOSNative
import SwiftUI

struct ContentView: View {
    private let emptyWorkspace = MyLifeOSWorkspacePayload(fields: [:])

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "ipad.and.iphone")
                    .font(.system(size: 44, weight: .regular))
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)

                Text("My Life OS")
                    .font(.largeTitle.weight(.semibold))

                Text("Private native development shell")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Text("This app is isolated from the web backend. No account, workspace, photo, or production service is connected.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: 420)

                Label("Backend not configured", systemImage: "lock.shield")
                    .font(.subheadline.weight(.medium))
                    .padding(.top, 8)
            }
            .padding(32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("My Life OS")
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("nativeDevelopmentShell")
        }
        .environment(\.myLifeOSWorkspacePayload, emptyWorkspace)
    }
}

private struct WorkspacePayloadKey: EnvironmentKey {
    static let defaultValue = MyLifeOSWorkspacePayload(fields: [:])
}

private extension EnvironmentValues {
    var myLifeOSWorkspacePayload: MyLifeOSWorkspacePayload {
        get { self[WorkspacePayloadKey.self] }
        set { self[WorkspacePayloadKey.self] = newValue }
    }
}
