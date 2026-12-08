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
    private(set) var isSigningInWithGoogle = false
    private(set) var googleSignInStatus = ""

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

        guard !isSigningInWithGoogle else { return false }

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

        guard let rootPresenter = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })?
            .windows.first(where: \.isKeyWindow)?
            .rootViewController else {
            presentAlert("Unable to start Google sign-in right now.")
            return false
        }
        let presenter = topmostViewController(from: rootPresenter)
        guard presenter.viewIfLoaded?.window != nil else {
            presentAlert("Unable to open Google sign-in from the current screen.")
            return false
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        isSigningInWithGoogle = true
        googleSignInStatus = "Connecting to Google..."
        defer {
            isSigningInWithGoogle = false
            googleSignInStatus = ""
        }

        do {
            let googleResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
            guard let idToken = googleResult.user.idToken?.tokenString else {
                presentAlert("Google did not return an ID token.")
                return false
            }

            googleSignInStatus = "Authenticating with Firebase..."
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: googleResult.user.accessToken.tokenString
            )
            let authResult = try await Auth.auth().signIn(with: credential)

            googleSignInStatus = "Saving your profile..."
            try await AppDatabase.shared.repositories.session.signIn(UserProfile(
                id: authResult.user.uid,
                name: googleResult.user.profile?.name ?? authResult.user.displayName ?? "",
                email: googleResult.user.profile?.email ?? authResult.user.email ?? "",
                provider: .google
            ))
            return true
        } catch {
            let stage = googleSignInStatus.lowercased()
            presentAlert("Google sign-in failed (\(stage)): \(error.localizedDescription)")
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

    private func topmostViewController(from viewController: UIViewController) -> UIViewController {
        if let presentedViewController = viewController.presentedViewController {
            return topmostViewController(from: presentedViewController)
        }
        if let navigationController = viewController as? UINavigationController,
           let visibleViewController = navigationController.visibleViewController {
            return topmostViewController(from: visibleViewController)
        }
        if let tabBarController = viewController as? UITabBarController,
           let selectedViewController = tabBarController.selectedViewController {
            return topmostViewController(from: selectedViewController)
        }
        return viewController
    }
}
