import SwiftUI
import PhotosUI
import FirebaseAuth
import GoogleSignIn

struct AccountSettingsView: View {
    let userProfile: UserProfileViewModel
    let onSignOut: () -> Void
    @State private var selectedPhoto: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSummary: SettingsSummary?
    @State private var isSigningOut = false
    @State private var signOutError: String?

    init(userProfile: UserProfileViewModel, onSignOut: @escaping () -> Void = {}) {
        self.userProfile = userProfile
        self.onSignOut = onSignOut
    }

    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.height < 740
            ScrollView {
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 19, weight: .medium))
                            .frame(width: 32, height: 32)
                            .overlay(Circle().stroke(AppColors.primary, lineWidth: 2))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Voltar")
                    Spacer()
                }

                SettingsProfileHeader(avatarSize: compact ? 64 : 80, userProfile: userProfile, selectedPhoto: $selectedPhoto) { selectedSummary = profileSummary }
                    .padding(.top, 2)
                    .padding(.bottom, compact ? 8 : 16)

                VStack(spacing: 2) {
                    ForEach(SettingsSummary.primaryOptions) { option in
                        SettingsOptionRow(option: option) {
                            selectedSummary = option.id == "profile" ? profileSummary : option
                        }
                    }
                }

                VStack(spacing: 0) {
                    ForEach(SettingsSummary.secondaryOptions) { option in
                        SettingsOptionRow(option: option) {
                            selectedSummary = option.id == "profile" ? profileSummary : option
                        }
                    }
                }
                .padding(.top, compact ? 8 : 16)

                Button {
                    selectedSummary = .signOut
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 24, weight: .light))
                            .frame(width: 48, height: 48)
                            .overlay(Circle().stroke(Color.gray.opacity(0.20), lineWidth: 0.7))
                        Text("Sair")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundStyle(AppColors.primary)
                    .frame(maxWidth: .infinity)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 34)
            .padding(.top, 8)
            .padding(.bottom, 8)
            .frame(maxWidth: 440)
            .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .buttonStyle(.plain)
        .foregroundStyle(AppColors.textPrimary)
        .background(.white)
        .scrollIndicators(.hidden)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .task { await userProfile.load() }
        .task(id: selectedPhoto) {
            guard let selectedPhoto else { return }
            do {
                guard let data = try await selectedPhoto.loadTransferable(type: Data.self) else {
                    throw WalletDatabaseError.invalidInput("Não foi possível abrir a foto.")
                }
                try Task.checkCancellation()
                await userProfile.savePhoto(data)
            } catch is CancellationError {
                return
            } catch {
                userProfile.errorMessage = error.localizedDescription
            }
        }
        .alert("Perfil", isPresented: Binding(
            get: { userProfile.errorMessage != nil },
            set: { if !$0 { userProfile.errorMessage = nil } }
        )) {
            Button("OK") { userProfile.errorMessage = nil }
        } message: {
            Text(userProfile.errorMessage ?? "")
        }
        .sheet(item: $selectedSummary) { summary in
            SettingsSummarySheet(
                summary: summary,
                isSigningOut: isSigningOut,
                onClose: { selectedSummary = nil },
                onSignOut: summary.id == "signout" ? { signOut() } : nil
            )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .alert("Não foi possível sair", isPresented: Binding(
            get: { signOutError != nil },
            set: { if !$0 { signOutError = nil } }
        )) {
            Button("OK", role: .cancel) { signOutError = nil }
        } message: {
            Text(signOutError ?? "")
        }
    }

    private func signOut() {
        guard !isSigningOut else { return }
        isSigningOut = true

        Task { @MainActor in
            do {
                try await AppDatabase.shared.repositories.session.signOut()
                try? Auth.auth().signOut()
                GIDSignIn.sharedInstance.signOut()
                isSigningOut = false
                selectedSummary = nil
                onSignOut()
            } catch {
                isSigningOut = false
                signOutError = error.localizedDescription
            }
        }
    }

    private var profileSummary: SettingsSummary {
        SettingsSummary(
            id: "current-profile", title: "Perfil",
            message: "Nome: \(userProfile.displayName)\nE-mail: \(userProfile.profile?.email ?? "Não informado")"
                + "\nAcesso: \(userProfile.profile?.provider.rawValue.capitalized ?? "Não informado")",
            isDemo: false
        )
    }
}

private struct SettingsProfileHeader: View {
    let avatarSize: CGFloat
    let userProfile: UserProfileViewModel
    @Binding var selectedPhoto: PhotosPickerItem?
    let onSelect: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                ZStack(alignment: .bottom) {
                    ProfileAvatarView(image: userProfile.avatar, size: avatarSize)
                    Text(userProfile.isSaving ? "Salvando…" : "Alterar")
                        .font(.system(size: 12))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(AppColors.textPrimary.opacity(0.65))
                }
                .frame(width: avatarSize, height: avatarSize)
                .clipShape(Circle())
            }
            .disabled(userProfile.isSaving)
            .accessibilityLabel("Alterar foto do perfil")

            Button(action: onSelect) {
                HStack(spacing: 14) {
                    Text(userProfile.displayName)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .font(.system(size: 27, weight: .bold))
                    Image(systemName: "pencil.line")
                        .font(.system(size: 25, weight: .light))
                        .foregroundStyle(Color(red: 0.38, green: 0.45, blue: 0.58))
                }
            }
            .accessibilityLabel("Ver perfil de \(userProfile.displayName)")
        }
    }
}

private struct SettingsOptionRow: View {
    let option: SettingsSummary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 28) {
                if let icon = option.icon {
                    Image(icon)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                        .frame(width: 44, height: 44)
                        .background(.white, in: Circle())
                        .shadow(color: .black.opacity(0.08), radius: 7, y: 5)
                        .accessibilityHidden(true)
                }
                Text(option.title)
                    .font(.system(size: 14))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(red: 0.23, green: 0.25, blue: 0.36))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: option.icon == nil ? 36 : 44)
            .contentShape(Rectangle())
        }
    }
}

private struct SettingsSummarySheet: View {
    let summary: SettingsSummary
    let isSigningOut: Bool
    let onClose: () -> Void
    let onSignOut: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text(summary.title)
                    .font(.title2.bold())
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Fechar resumo")
            }
            if summary.isDemo {
                Text("Dados de demonstração")
                    .font(.caption)
                    .foregroundStyle(AppColors.primary)
            }
            Text(summary.message)
                .font(.body)
                .foregroundStyle(AppColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let onSignOut {
                VStack(spacing: 10) {
                    Button {
                        onSignOut()
                    } label: {
                        HStack {
                            if isSigningOut {
                                ProgressView().tint(.white)
                            }
                            Text(isSigningOut ? "Saindo..." : "Confirmar saída")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppColors.primary, in: Capsule())
                    }
                    .disabled(isSigningOut)

                    Button("Cancelar", action: onClose)
                        .font(.headline)
                        .foregroundStyle(AppColors.primary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
            } else {
                Button("Entendi", action: onClose)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppColors.primary, in: Capsule())
            }
        }
        .padding(28)
        .padding(.top, 12)
        .background(.white)
    }
}

private struct SettingsSummary: Identifiable {
    let id: String
    let title: String
    var icon: String? = nil
    let message: String
    var isDemo = true

    static let primaryOptions: [SettingsSummary] = [
        .init(id: "profile", title: "Perfil", icon: "settings_profile",
              message: "Italo Rocha\nitalo@exemplo.com\nRecife, Pernambuco\nCadastro verificado."),
        .init(id: "notifications", title: "Notificações", icon: "settings_notification",
              message: "Você recebeu R$ 250,00.\nCompra de R$ 89,90 aprovada.\nLembrete: sua fatura vence em 15/12.\n3 notificações de exemplo."),
        .init(id: "wallet", title: "Sua Wallet", icon: "settings_wallet",
              message: "Saldo disponível: R$ 8.640,00\n2 cartões cadastrados\nÚltima compra: R$ 89,90\nResumo fictício da carteira."),
        .init(id: "login", title: "Configurações Login", icon: "settings_login",
              message: "Face ID: ativado\nVerificação em duas etapas: ativada\nÚltimo acesso: hoje, às 09:41\nDispositivo: iPhone."),
        .init(id: "phone", title: "Central RM e Interior", icon: "settings_support",
              message: "Atendimento de demonstração\nRegião metropolitana: 4000-0000\nInterior: 0800 000 0000\nSegunda a sexta, das 8h às 18h.")
    ]

    static let secondaryOptions: [SettingsSummary] = [
        .init(id: "connected", title: "Conta conectada",
              message: "Conta de exemplo: italo@exemplo.com\nProvedor: Google\nSincronização: atualizada."),
        .init(id: "privacy", title: "Privacidade e Segurança",
              message: "Dados protegidos por criptografia.\nCompartilhamento de dados: desativado.\nPermissões de demonstração: notificações e biometria."),
        .init(id: "access", title: "Configurações de Login",
              message: "Senha atualizada há 7 dias.\nBiometria habilitada.\nSessão de exemplo ativa neste iPhone."),
        .init(id: "digital", title: "Suporte Digital",
              message: "Protocolo fictício: NUBO-2026-001\nAssunto: dúvidas sobre a carteira\nStatus: atendimento disponível\nTempo estimado: 5 minutos.")
    ]

    static let photo = SettingsSummary(id: "photo", title: "Foto do perfil",
                                      message: "Foto de demonstração do perfil de Italo. A troca de foto será disponibilizada quando o cadastro estiver conectado.")
    static let name = SettingsSummary(id: "name", title: "Nome do perfil",
                                     message: "Nome: Italo Rocha\nNome de exibição: Italo\nEstas informações são fictícias e não alteram seu cadastro.")
    static let signOut = SettingsSummary(id: "signout", title: "Sair",
                                        message: "Deseja encerrar sua sessão atual? Você voltará para a tela inicial do Nubo.")
}

#Preview {
    NavigationStack {
        AccountSettingsView(userProfile: UserProfileViewModel(repository: AppDatabase.shared.repositories.session))
    }
}
