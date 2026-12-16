import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()
    @State private var isWelcomePresented = false
    @State private var isRegisterPresented = false
    let onSignOut: () -> Void

    init(onSignOut: @escaping () -> Void = {}) {
        self.onSignOut = onSignOut
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let scale = min(geometry.size.width / 285, geometry.size.height / 616)

                ZStack(alignment: .top) {
                    Color.white

                    Image("login_header")
                        .resizable()
                        .frame(height: 115 * scale)
                        .accessibilityHidden(true)

                    ScrollView {
                        VStack(spacing: 0) {
                            LoginBrand(scale: scale)
                                .padding(.top, 58 * scale)

                            LoginHeading(scale: scale)
                                .padding(.top, 35 * scale)

                            VStack(spacing: 15 * scale) {
                                LoginViewInputField(
                                    title: "Email",
                                    icon: "login_profile",
                                    text: $viewModel.credentials.email,
                                    isPassword: false,
                                    isPasswordVisible: $viewModel.isPasswordVisible,
                                    scale: scale
                                )

                                LoginViewInputField(
                                    title: "Senha",
                                    icon: "login_key",
                                    text: $viewModel.credentials.password,
                                    isPassword: true,
                                    isPasswordVisible: $viewModel.isPasswordVisible,
                                    scale: scale
                                )
                            }
                            .padding(.top, 33 * scale)
                            .padding(.horizontal, 24 * scale)

                            Button {
                                Task { @MainActor in
                                    isWelcomePresented = await viewModel.login()
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    if viewModel.isLoggingIn {
                                        ProgressView()
                                            .tint(.white)
                                    }
                                    Text(viewModel.isLoggingIn ? "Entrando..." : "Login")
                                }
                                    .font(.system(size: 13 * scale, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 170 * scale, height: 50 * scale)
                                    .background(AppColors.primary, in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.isLoggingIn || viewModel.isRegistering)
                            .opacity(viewModel.isLoggingIn ? 0.7 : 1)
                            .padding(.top, 30 * scale)

                            HStack(spacing: 2 * scale) {
                                Text("Ainda não tem uma conta?")
                                    .foregroundStyle(Color(white: 0.75))
                                Button("Cadastre-se") {
                                    isRegisterPresented = true
                                }
                                    .foregroundStyle(AppColors.primary)
                            }
                            .font(.system(size: 8 * scale))
                            .padding(.top, 15 * scale)

                            Text("ou entre com")
                                .font(.system(size: 9 * scale))
                                .foregroundStyle(Color(white: 0.75))
                                .padding(.top, 35 * scale)

                            HStack(spacing: 8 * scale) {
                                LoginProviderButton(
                                    provider: "Google",
                                    scale: scale
                                ) {
                                    Task { @MainActor in
                                        isWelcomePresented = await viewModel.loginWith(provider: "Google")
                                    }
                                }

                                LoginProviderButton(provider: "Apple", scale: scale) {
                                    Task { @MainActor in
                                        isWelcomePresented = await viewModel.loginWith(provider: "Apple")
                                    }
                                }
                            }
                            .disabled(viewModel.isSigningInWithGoogle || viewModel.isLoggingIn || viewModel.isRegistering)
                            .padding(.horizontal, 22 * scale)
                            .padding(.top, 34 * scale)
                            .padding(.bottom, 40 * scale)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: geometry.size.height, alignment: .top)
                    }
                    .scrollIndicators(.hidden)
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .ignoresSafeArea(.container)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $isRegisterPresented) {
                RegisterView(onSignOut: onSignOut)
            }
            .navigationDestination(isPresented: $isWelcomePresented) {
                HomeView(onSignOut: onSignOut)
            }
        }
        .statusBarHidden()
        .alert("Nubo", isPresented: $viewModel.isAlertPresented) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.alertMessage)
        }
    }
}

private struct LoginBrand: View {
    let scale: CGFloat

    var body: some View {
        Image("nubo_smart_wallet")
            .resizable()
            .scaledToFit()
            .frame(width: 225 * scale, height: 75 * scale)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Nubo Smart Wallet")
    }
}

private struct LoginHeading: View {
    let scale: CGFloat

    var body: some View {
        VStack(spacing: 4 * scale) {
            Text("Acesse sua conta")
                .font(.system(size: 19 * scale, weight: .bold))
                .foregroundStyle(Color(red: 0.075, green: 0.004, blue: 0.22))

            Text("Gerencie seus cartões com\nsegurança e praticidade")
                .font(.system(size: 10 * scale, weight: .medium))
                .foregroundStyle(Color(white: 0.55))
                .multilineTextAlignment(.center)
        }
    }
}

private struct LoginViewInputField: View {
    let title: String
    let icon: String
    @Binding var text: String
    let isPassword: Bool
    @Binding var isPasswordVisible: Bool
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 13 * scale) {
            Image(icon)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color(white: 0.55))
                .frame(width: 18 * scale, height: 18 * scale)
                .accessibilityHidden(true)

            Group {
                if isPassword && !isPasswordVisible {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                }
            }
            .textFieldStyle(.plain)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(isPassword ? .default : .emailAddress)
            .textContentType(isPassword ? .password : .emailAddress)
            .font(.system(size: 12 * scale))
            .foregroundStyle(Color(white: 0.35))
            .tint(AppColors.primary)
            .frame(maxWidth: .infinity, alignment: .leading)

            if isPassword {
                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                        .font(.system(size: 15 * scale, weight: .regular))
                        .foregroundStyle(Color(white: 0.55))
                        .frame(minWidth: 30 * scale, minHeight: 40 * scale)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPasswordVisible ? "Ocultar senha" : "Mostrar senha")
            }
        }
        .padding(.horizontal, 15 * scale)
        .frame(height: 42 * scale)
        .background(Color(red: 0.95, green: 0.945, blue: 0.965), in: RoundedRectangle(cornerRadius: 12 * scale))
    }
}

struct LoginProviderButton: View {
    let provider: String
    let scale: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10 * scale) {
                if provider == "Google" {
                    GoogleLoginMark()
                        .frame(width: 18 * scale, height: 18 * scale)
                } else {
                    Image("login_apple")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18 * scale, height: 20 * scale)
                }

                Text(provider)
                    .font(.system(size: 14 * scale, weight: provider == "Google" ? .medium : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(provider == "Google" ? Color(white: 0.45) : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 42 * scale)
            .background(provider == "Google" ? Color.white : Color.black, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(Color.black.opacity(0.04), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.18), radius: 1, x: 0, y: 1.5)
        }
        .buttonStyle(LoginProviderButtonStyle())
        .accessibilityLabel("Entrar com \(provider)")
    }
}

private struct LoginProviderButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        // Preserve provider colors while disabled during another sign-in request.
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

// Draw the multicolor mark as vector artwork so it remains sharp at every size.
private struct GoogleLoginMark: View {
    var body: some View {
        Canvas { context, size in
            let factor = size.width / 24
            context.scaleBy(x: factor, y: factor)
            for (start, end, color) in [
                (45.0, 135.0, Color.green),
                (135.0, 195.0, Color.yellow),
                (195.0, 315.0, Color.red),
                (0.0, 45.0, Color.blue)
            ] {
                var arc = Path()
                arc.addArc(center: CGPoint(x: 12, y: 12), radius: 9,
                           startAngle: .degrees(start), endAngle: .degrees(end), clockwise: false)
                context.stroke(arc, with: .color(color), lineWidth: 4.5)
            }
            context.fill(Path(CGRect(x: 12, y: 10, width: 11, height: 4.5)), with: .color(.blue))
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    LoginView()
}
