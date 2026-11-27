import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()
    @State private var isWelcomePresented = false

    private let titleColor = Color(red: 0.20, green: 0.09, blue: 0.34)
    private let accentColor = Color(red: 0.44, green: 0.20, blue: 0.73)

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let contentHeight = geometry.size.height

                ZStack {
                    Color(uiColor: .systemBackground)
                        .ignoresSafeArea()

                    ScrollView {
                        VStack(spacing: 0) {
                            Text("Wallet App")
                                .font(.system(size: 23, weight: .bold))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(titleColor)
                                .padding(.top, contentHeight * 0.14)

                            Text("Sign up with")
                                .font(.system(size: 10))
                                .foregroundStyle(.gray.opacity(0.55))
                                .padding(.top, contentHeight * 0.09)
                                .padding(.bottom, 25)

                            HStack(spacing: 18) {
                                socialButton(provider: "Google")
                                socialButton(provider: "Facebook")
                            }

                            VStack(spacing: 18) {
                                LoginInputField(
                                    title: "Username",
                                    icon: "person",
                                    text: $viewModel.credentials.username,
                                    isPassword: false,
                                    isPasswordVisible: $viewModel.isPasswordVisible
                                )

                                LoginInputField(
                                    title: "Password",
                                    icon: "key",
                                    text: $viewModel.credentials.password,
                                    isPassword: true,
                                    isPasswordVisible: $viewModel.isPasswordVisible
                                )
                            }
                            .padding(.top, 38)

                            Button {
                                viewModel.login()
                            } label: {
                                Text("Login")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 193, height: 63)
                                    .background(accentColor, in: RoundedRectangle(cornerRadius: 16))
                            }
                            .padding(.top, 60)

                            HStack(spacing: 3) {
                                Text("Don’t have an account yet?")
                                    .foregroundStyle(.gray.opacity(0.55))
                                Button("Register") {
                                    viewModel.register()
                                }
                                .foregroundStyle(Color(red: 0.42, green: 0.70, blue: 1.0))
                            }
                            .font(.system(size: 10))
                            .padding(.top, 11)
                            .padding(.bottom, 28)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: contentHeight, alignment: .top)
                        .padding(.horizontal, 30)
                        .frame(maxWidth: 420)
                        .frame(maxWidth: .infinity)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .navigationDestination(isPresented: $isWelcomePresented) {
                WelcomeView()
            }
        }
        .alert("Mabank Wallet", isPresented: $viewModel.isAlertPresented) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.alertMessage)
        }
    }

    private func socialButton(provider: String) -> some View {
        Button {
            Task { @MainActor in
                isWelcomePresented = await viewModel.loginWith(provider: provider)
            }
        } label: {
            HStack(spacing: 10) {
                if provider == "Google" && viewModel.isSigningInWithGoogle {
                    ProgressView()
                        .tint(.gray)
                    Text(viewModel.googleSignInStatus)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                } else if provider == "Google" {
                    Text("G")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(
                            AngularGradient(
                                colors: [.blue, .green, .yellow, .red, .blue],
                                center: .center
                            )
                        )
                } else {
                    Text("f")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                }

                Text(provider)
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(provider == "Google" ? Color.gray.opacity(0.65) : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                provider == "Google" ? Color.white : Color(red: 0.25, green: 0.40, blue: 0.76),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 4)
        }
        .disabled(viewModel.isSigningInWithGoogle)
        .buttonStyle(.plain)
    }
}

private struct LoginInputField: View {
    let title: String
    let icon: String
    @Binding var text: String
    let isPassword: Bool
    @Binding var isPasswordVisible: Bool

    var body: some View {
        HStack(spacing: 18) {
            Image(systemName: icon)
                .font(.system(size: 19))
                .foregroundStyle(.gray.opacity(0.8))
                .frame(width: 22)

            Group {
                if isPassword && !isPasswordVisible {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .font(.system(size: 15))

            if isPassword {
                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                        .font(.system(size: 18))
                        .foregroundStyle(.gray.opacity(0.8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 54)
        .background(Color(red: 0.95, green: 0.95, blue: 0.95), in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    LoginView()
}
