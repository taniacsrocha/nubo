import Foundation
import Observation
import GoogleSignIn
import FirebaseAuth
import FirebaseCore
import UIKit

@MainActor
@Observable
final class LoginViewModel {
    var credentials = LoginCredentials()
    var isPasswordVisible = false
    var isAlertPresented = false
    var alertMessage = ""

    func login() {
        guard !credentials.username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !credentials.password.isEmpty else {
            presentAlert("Enter your username and password to continue.")
            return
        }

        presentAlert("Authentication is not configured yet.")
    }

    func loginWith(provider: String) async -> Bool {
        guard provider == "Google" else {
            presentAlert("\(provider) sign-in is not configured yet.")
            return false
        }

        guard let firebaseApp = FirebaseApp.app(),
              let clientID = firebaseApp.options.clientID,
              !clientID.isEmpty else {
            presentAlert("Add GoogleService-Info.plist from your Firebase project to the app.")
            return false
        }

        let clientIDSuffix = ".apps.googleusercontent.com"
        guard clientID.hasSuffix(clientIDSuffix) else {
            presentAlert("Google sign-in needs a valid iOS OAuth Client ID.")
            return false
        }

        let clientIDValue = clientID.replacingOccurrences(of: clientIDSuffix, with: "")
        let expectedURLScheme = "com.googleusercontent.apps.\(clientIDValue)"
        let urlTypes = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        let urlSchemes = urlTypes.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        guard urlSchemes.contains(expectedURLScheme) else {
            presentAlert("Add the REVERSED_CLIENT_ID from GoogleService-Info.plist to Info.plist.")
            return false
        }

        guard let presenter = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })?
            .windows.first(where: \.isKeyWindow)?
            .rootViewController else {
            presentAlert("Unable to start Google sign-in right now.")
            return false
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        do {
            let googleResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
            guard let idToken = googleResult.user.idToken?.tokenString else {
                presentAlert("Google did not return an ID token.")
                return false
            }

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: googleResult.user.accessToken.tokenString
            )
            try await Auth.auth().signIn(with: credential)
            return true
        } catch {
            presentAlert("Google sign-in failed: \(error.localizedDescription)")
            return false
        }
    }

    func register() {
        presentAlert("Account registration is not configured yet.")
    }

    private func presentAlert(_ message: String) {
        alertMessage = message
        isAlertPresented = true
    }
}
