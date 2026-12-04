import SwiftUI

struct CardSettingsView: View {
    let viewModel: WalletViewModel
    let onBack: () -> Void

    @State private var selectedCardType: CardType = .physical
    @State private var activeInfoAlert: CardSettingsAlert?

    private var selectedCard: WalletCard? {
        viewModel.cards.first { $0.isVirtual == (selectedCardType == .virtual) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Meus cartões")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text("\(viewModel.cards.count) cartões na sua carteira")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        activeInfoAlert = .addCard
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 19, weight: .medium))
                            .foregroundStyle(AppColors.primary)
                            .frame(width: 44, height: 44)
                            .background(Color.gray.opacity(0.13), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Adicionar cartão")
                }

                cardTypeSelector

                if viewModel.isLoading && viewModel.cards.isEmpty {
                    ProgressView("Carregando cartões...")
                        .frame(maxWidth: .infinity, minHeight: 240)
                } else if let selectedCard {
                    Image("seus_cards_image")
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel("Cartões Nubo")

                    NavigationLink(destination: CardDetailsView(card: selectedCard, viewModel: viewModel)) {
                        HStack(spacing: 12) {
                            Text("Mostrar detalhes")
                            Image(systemName: "arrow.right")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .frame(height: 52)
                        .background(AppColors.primary, in: Capsule())
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)

                    Text("Configurações do cartão")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(AppColors.textPrimary)
                        .padding(.top, 8)

                    settingsPanel(for: selectedCard)
                } else {
                    ContentUnavailableView(
                        selectedCardType == .physical ? "Nenhum cartão físico" : "Nenhum cartão virtual",
                        systemImage: "creditcard",
                        description: Text("Seus cartões aparecerão aqui.")
                    )
                    .frame(minHeight: 230)
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(Color(red: 0.975, green: 0.975, blue: 0.98))
        .alert(item: $activeInfoAlert) { alert in
            Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .overlay(Circle().stroke(AppColors.primary, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Voltar")
            Spacer()
        }
        .padding(.top, 12)
    }

    private var cardTypeSelector: some View {
        HStack(spacing: 4) {
            ForEach(CardType.allCases) { type in
                Button {
                    selectedCardType = type
                } label: {
                    Text(type.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(selectedCardType == type ? .white : Color(white: 0.25))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background {
                            if selectedCardType == type {
                                Capsule().fill(AppColors.primary)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(.white, in: Capsule())
    }

    private func settingsPanel(for card: WalletCard) -> some View {
        let preferences = viewModel.preferences(for: card.id)

        return VStack(spacing: 0) {
            preferenceToggle(
                title: "Pagamentos online",
                iconName: "payment",
                isOn: preferences.onlinePayments
            ) { updated in
                var next = preferences
                next.onlinePayments = updated
                Task { await viewModel.updatePreferences(next, for: card.id) }
            }

            Divider().padding(.leading, 50)

            preferenceToggle(
                title: "Pagamentos por aproximação",
                iconName: "contactless",
                isOn: preferences.contactlessPayments
            ) { updated in
                var next = preferences
                next.contactlessPayments = updated
                Task { await viewModel.updatePreferences(next, for: card.id) }
            }

            Divider().padding(.leading, 50)

            preferenceToggle(
                title: "Saques em caixas eletrônicos",
                iconName: nil,
                systemImage: "banknote",
                isOn: preferences.atmWithdrawals
            ) { updated in
                var next = preferences
                next.atmWithdrawals = updated
                Task { await viewModel.updatePreferences(next, for: card.id) }
            }

            Divider().padding(.leading, 50)

            Button {
                activeInfoAlert = .pin
            } label: {
                settingsRow(
                    title: "Alterar senha do cartão",
                    iconName: "login_key",
                    trailing: "chevron.right"
                )
            }
            .buttonStyle(.plain)

            Divider().padding(.leading, 50)

            Button {
                var next = preferences
                next.isBlocked.toggle()
                Task { await viewModel.updatePreferences(next, for: card.id) }
            } label: {
                settingsRow(
                    title: preferences.isBlocked ? "Desbloquear cartão" : "Bloquear cartão",
                    iconName: nil,
                    systemImage: "nosign",
                    isDestructive: !preferences.isBlocked,
                    trailing: "chevron.right"
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .background(.white, in: RoundedRectangle(cornerRadius: 22))
    }

    private func preferenceToggle(
        title: String,
        iconName: String?,
        systemImage: String? = nil,
        isOn: Bool,
        setValue: @escaping (Bool) -> Void
    ) -> some View {
        Toggle(isOn: Binding(get: { isOn }, set: setValue)) {
            settingsRow(title: title, iconName: iconName, systemImage: systemImage)
        }
        .tint(.green)
        .frame(minHeight: 62)
        .padding(.horizontal, 8)
    }

    private func settingsRow(
        title: String,
        iconName: String?,
        systemImage: String? = nil,
        isDestructive: Bool = false,
        trailing: String? = nil
    ) -> some View {
        HStack(spacing: 12) {
            Group {
                if let iconName {
                    Image(iconName)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .resizable()
                        .scaledToFit()
                }
            }
            .foregroundStyle(isDestructive ? .red : Color(white: 0.38))
            .frame(width: 28, height: 28)
            .frame(width: 40)

            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.22))
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            if let trailing {
                Image(systemName: trailing)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.gray)
            }
        }
        .frame(minHeight: 62)
        .contentShape(Rectangle())
    }
}

private enum CardType: String, CaseIterable, Identifiable {
    case physical
    case virtual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .physical: "Cartão físico"
        case .virtual: "Cartão virtual"
        }
    }
}

private enum CardSettingsAlert: Identifiable {
    case addCard
    case pin

    var id: String {
        switch self {
        case .addCard: "add-card"
        case .pin: "pin"
        }
    }

    var title: String {
        switch self {
        case .addCard: "Adicionar cartão"
        case .pin: "Alterar senha"
        }
    }

    var message: String {
        switch self {
        case .addCard: "O cadastro de novos cartões será conectado ao serviço de cartões."
        case .pin: "A alteração da senha ficará disponível quando o serviço bancário for integrado."
        }
    }
}
