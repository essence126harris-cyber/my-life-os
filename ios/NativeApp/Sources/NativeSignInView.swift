import AuthenticationServices
import CryptoKit
import GoogleSignIn
import SwiftUI
import UIKit

private enum NativeSignInConfiguration {
    static let googleClientID = "245566209480-bn1v6jv0d6gl556nlhouh433naueoceh.apps.googleusercontent.com"
}

struct NativeSignInView: View {
    @EnvironmentObject private var authentication: NativeAuthenticationController
    @State private var currentNonce: String?
    @State private var message: String?

    var body: some View {
        ZStack {
            Color(red: 0.055, green: 0.047, blue: 0.050).ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer()
                Text("MY LIFE OS")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(Color(red: 0.73, green: 0.56, blue: 0.37))
                Text("A calmer way\nto manage it all.")
                    .font(.system(size: 38, weight: .regular, design: .serif))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 0.94, green: 0.89, blue: 0.82))
                Text("Sign in to your private workspace")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.65))
                VStack(spacing: 14) {
                    SignInWithAppleButton(.signIn, onRequest: { request in
                        let nonce = Self.randomNonce()
                        currentNonce = nonce
                        request.nonce = Self.sha256(nonce)
                        request.requestedScopes = [.email, .fullName]
                    }, onCompletion: handleAppleCompletion)
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Button(action: signInWithGoogle) {
                        HStack(spacing: 10) {
                            Image(systemName: "g.circle.fill").font(.title3)
                            Text("Continue with Google").font(.system(.headline, design: .rounded))
                        }
                        .foregroundStyle(Color(red: 0.12, green: 0.12, blue: 0.13))
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(.white, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(authentication.isBusy)
                }
                .frame(maxWidth: 360)
                if authentication.isBusy {
                    ProgressView().tint(Color(red: 0.73, green: 0.56, blue: 0.37))
                }
                if let message {
                    Text(message).font(.footnote).foregroundStyle(.orange).multilineTextAlignment(.center)
                }
                if case .unavailable(let reason) = authentication.state {
                    Text(reason).font(.footnote).foregroundStyle(.orange).multilineTextAlignment(.center)
                }
                Spacer()
                Text("Your native account is separate from the existing web app account.")
                    .font(.caption2).foregroundStyle(.white.opacity(0.45))
                    .multilineTextAlignment(.center)
            }
            .padding(28)
        }
        .task {
            if let url = NativeRuntimeConfiguration.supabaseURL {
                GIDSignIn.sharedInstance.configuration = GIDConfiguration(
                    clientID: NativeSignInConfiguration.googleClientID,
                    serverClientID: nil
                )
                _ = url
            }
        }
    }

    private func handleAppleCompletion(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .failure:
            currentNonce = nil
            message = "Apple sign-in was cancelled or could not be completed."
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let tokenData = credential.identityToken,
                  let token = String(data: tokenData, encoding: .utf8),
                  let nonce = currentNonce else {
                message = "Apple did not return a valid identity token."
                return
            }
            currentNonce = nil
            Task { await authentication.signIn(provider: .apple, idToken: token, nonce: nonce) }
        }
    }

    private func signInWithGoogle() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first,
              let root = scene.windows.first(where: \.isKeyWindow)?.rootViewController else {
            message = "Google sign-in is not available in this window."
            return
        }
        Task {
            do {
                let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: root)
                guard let token = result.user.idToken?.tokenString else {
                    message = "Google did not return an ID token."
                    return
                }
                await authentication.signIn(provider: .google, idToken: token, nonce: nil)
            } catch {
                message = "Google sign-in was cancelled or could not be completed."
            }
        }
    }

    private static func randomNonce(length: Int = 32) -> String {
        precondition(length > 0)
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remaining = length
        while remaining > 0 {
            var bytes = [UInt8](repeating: 0, count: 16)
            let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
            guard status == errSecSuccess else { fatalError("Unable to generate secure nonce.") }
            for byte in bytes where remaining > 0 {
                if Int(byte) < charset.count {
                    result.append(charset[Int(byte)])
                    remaining -= 1
                }
            }
        }
        return result
    }

    private static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
