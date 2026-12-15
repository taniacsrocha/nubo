import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = LoginViewModel()
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @State private var isHomePresented = false
    let onSignOut: () -> Void

    init(onSignOut: @escaping () -> Void = {}) {
        self.onSignOut = onSignOut
    }

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / 285, geometry.size.height / 616)

            ScrollView {
                VStack(spacing: 0) {
                    RegisterHeading(scale: scale)

                    Text("Cadastre-se com")
                        .font(.system(size: 8 * scale))
                        .foregroundStyle(Color(white: 0.75))
                        .padding(.top, 33 * scale)

                    VStack(spacing: 15 * scale) {
                        RegisterInputField(
                            title: "Nome", icon: "login_profile", text: $name,
                            contentType: .name, scale: scale
                        )

                        RegisterInputField(
                            title: "Email", icon: "envelope", isSystemIcon: true,
                            text: $email, contentType: .emailAddress,
                            keyboardType: .emailAddress, scale: scale
                        )

                        RegisterInputField(
                            title: "Senha", icon: "login_key", text: $password,
                            contentType: .newPassword, isPassword: true,
                            isPasswordVisible: isPasswordVisible,
                            togglePasswordVisibility: { isPasswordVisible.toggle() },
                            scale: scale
                        )
                    }
                    .padding(.horizontal, 19 * scale)
                    .padding(.top, 14 * scale)

                    Button {
                        Task { @MainActor in
                            let registered = await viewModel.register(
                                name: name,
                                email: email,
                                password: password
                            )
                            if registered {
                                dismiss()
                            }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if viewModel.isRegistering {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text(viewModel.isRegistering ? "Cadastrando..." : "Cadastre-se")
                                .font(.system(size: 13 * scale, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(width: 180 * scale, height: 48 * scale)
                        .background(AppColors.primary, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isRegistering)
                    .opacity(viewModel.isRegistering ? 0.7 : 1)
                    .padding(.top, 28 * scale)

                    HStack(spacing: 2 * scale) {
                        Text("Você tem uma conta?")
                            .foregroundStyle(Color(white: 0.75))

                        Button("Faça login") {
                            dismiss()
                        }
                        .foregroundStyle(AppColors.primary)
                    }
                    .font(.system(size: 8 * scale))
                    .padding(.top, 9 * scale)

                    HStack(spacing: 8 * scale) {
                        LoginProviderButton(
                            provider: "Google", scale: scale
                        ) {
                            Task { @MainActor in
                                isHomePresented = await viewModel.loginWith(provider: "Google")
                            }
                        }

                        LoginProviderButton(provider: "Apple", scale: scale) {
                            Task { @MainActor in
                                isHomePresented = await viewModel.loginWith(provider: "Apple")
                            }
                        }
                    }
                    .disabled(viewModel.isSigningInWithGoogle || viewModel.isRegistering)
                    .padding(.horizontal, 19 * scale)
                    .padding(.top, 37 * scale)
                    .padding(.bottom, 40 * scale)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height, alignment: .top)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(.white)
        }
        .ignoresSafeArea(.container)
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .statusBarHidden()
        .navigationDestination(isPresented: $isHomePresented) {
            HomeView(onSignOut: onSignOut)
        }
        .alert("Nubo", isPresented: $viewModel.isAlertPresented) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.alertMessage)
        }
    }
}

private struct RegisterHeading: View {
    let scale: CGFloat

    var body: some View {
        VStack(spacing: 24 * scale) {
            Image("nubo_onboarding_cards")
                .resizable()
                .scaledToFit()
                .frame(width: 90 * scale, height: 90 * scale)
                .accessibilityLabel("Nubo")

            Text("Sua liberdade financeira\ncomeça aqui.")
                .font(.system(size: 15 * scale, weight: .semibold))
                .foregroundStyle(Color(red: 0.20, green: 0.06, blue: 0.37))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 43 * scale)
    }
}

private struct RegisterInputField: View {
    let title: String
    let icon: String
    var isSystemIcon = false
    @Binding var text: String
    let contentType: UITextContentType
    var keyboardType: UIKeyboardType = .default
    var isPassword = false
    var isPasswordVisible = false
    var togglePasswordVisibility: () -> Void = {}
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 13 * scale) {
            Group {
                if isSystemIcon {
                    Image(systemName: icon)
                        .resizable()
                } else {
                    Image(icon)
                        .renderingMode(.template)
                        .resizable()
                }
            }
            .scaledToFit()
            .frame(width: 18 * scale, height: 18 * scale)
            .foregroundStyle(Color(white: 0.55))
            .accessibilityHidden(true)

            Group {
                if isPassword && !isPasswordVisible {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                }
            }
            .textFieldStyle(.plain)
            .textContentType(contentType)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(contentType == .name ? .words : .never)
            .autocorrectionDisabled()
            .font(.system(size: 12 * scale))
            .foregroundStyle(Color(white: 0.35))
            .tint(AppColors.primary)
            .frame(maxWidth: .infinity, alignment: .leading)

            if isPassword {
                Button(action: togglePasswordVisibility) {
                    Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                        .font(.system(size: 15 * scale))
                        .foregroundStyle(Color(white: 0.55))
                        .frame(minWidth: 30 * scale, minHeight: 40 * scale)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPasswordVisible ? "Ocultar senha" : "Mostrar senha")
            }
        }
        .padding(.horizontal, 15 * scale)
        .frame(height: 41 * scale)
        .background(
            Color(red: 0.95, green: 0.945, blue: 0.965),
            in: RoundedRectangle(cornerRadius: 12 * scale)
        )
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
