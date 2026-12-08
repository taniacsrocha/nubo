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
    private(set) var isRegistering = false
    private(set) var isLoggingIn = false

    func login() async -> Bool {
        guard !isLoggingIn else { return false }

        let email = credentials.email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !email.isEmpty else {
            presentAlert("Informe seu email para continuar.")
            return false
        }
        guard !credentials.password.isEmpty else {
            presentAlert("Informe sua senha para continuar.")
            return false
        }
        guard FirebaseApp.app() != nil else {
            presentAlert("O Firebase não está configurado neste app.")
            return false
        }

        isLoggingIn = true
        defer { isLoggingIn = false }

        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: credentials.password)
            try await AppDatabase.shared.repositories.session.signIn(UserProfile(
                id: result.user.uid,
                name: result.user.displayName ?? email,
                email: result.user.email ?? email,
                provider: .email
            ))
            return true
        } catch {
            presentAlert(authenticationErrorMessage(for: error))
            return false
        }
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

    func register(name: String, email: String, password: String) async -> Bool {
        guard !isRegistering else { return false }

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            presentAlert("Informe seu nome para continuar.")
            return false
        }
        guard !trimmedEmail.isEmpty else {
            presentAlert("Informe seu email para continuar.")
            return false
        }
        guard password.count >= 6 else {
            presentAlert("A senha deve ter pelo menos 6 caracteres.")
            return false
        }
        guard FirebaseApp.app() != nil else {
            presentAlert("O Firebase não está configurado neste app.")
            return false
        }

        isRegistering = true
        defer { isRegistering = false }

        do {
            let result = try await Auth.auth().createUser(withEmail: trimmedEmail, password: password)
            let profileChange = result.user.createProfileChangeRequest()
            profileChange.displayName = trimmedName
            try await profileChange.commitChanges()

            try await AppDatabase.shared.repositories.session.signIn(UserProfile(
                id: result.user.uid,
                name: trimmedName,
                email: result.user.email ?? trimmedEmail,
                provider: .email
            ))
            return true
        } catch {
            presentAlert(authenticationErrorMessage(for: error))
            return false
        }
    }

    private func authenticationErrorMessage(for error: Error) -> String {
        let nsError = error as NSError
        guard nsError.domain == AuthErrorDomain,
              let code = AuthErrorCode(rawValue: nsError.code) else {
            return "Não foi possível autenticar: \(error.localizedDescription)"
        }

        return switch code {
        case .emailAlreadyInUse:
            "Este email já está cadastrado. Faça login ou use outro email."
        case .invalidEmail:
            "O email informado é inválido."
        case .weakPassword:
            "A senha é muito fraca. Use pelo menos 6 caracteres."
        case .operationNotAllowed:
            "O provedor Email/senha está desativado no Firebase. Ative-o em Authentication > Sign-in method."
        case .invalidCredential, .wrongPassword, .userNotFound:
            "Email ou senha incorretos."
        case .userDisabled:
            "Esta conta está desativada no Firebase."
        default:
            "Não foi possível autenticar: \(error.localizedDescription)"
        }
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
