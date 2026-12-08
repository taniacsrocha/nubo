import SwiftUI

struct CardSettingsView: View {
    let viewModel: WalletViewModel
    let onBack: () -> Void

    @State private var selectedCardType: CardType = .physical
    @State private var activeInfoAlert: CardSettingsAlert?

    private var selectedCards: [WalletCard] {
        viewModel.cards.filter { $0.isVirtual == (selectedCardType == .virtual) }
    }

    private var physicalCardCount: Int {
        viewModel.cards.filter { !$0.isVirtual }.count
    }

    private var virtualCardCount: Int {
        viewModel.cards.filter(\.isVirtual).count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Meus cartões")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(Color(white: 0.21))
                        Text("\(physicalCardCount) \(physicalCardCount == 1 ? "cartão físico" : "cartões físicos"), \(virtualCardCount) \(virtualCardCount == 1 ? "cartão virtual" : "cartões virtuais")")
                            .font(.system(size: 15))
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
                } else if !selectedCards.isEmpty {
                    ForEach(selectedCards) { card in
                        VStack(spacing: 18) {
                            cardStack(for: card)

                            NavigationLink(destination: CardDetailsView(card: card, viewModel: viewModel)) {
                                HStack(spacing: 12) {
                                    Text("Ver detalhes")
                                    Image(systemName: "arrow.right")
                                }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 20)
                                .frame(height: 46)
                                .background(AppColors.primary, in: Capsule())
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)

                            Text("Configurações do cartão")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(Color(white: 0.21))
                                .padding(.top, 4)

                            settingsPanel(for: card)
                        }
                        .padding(.bottom, 12)
                    }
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
            .padding(.bottom, 30)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(.white)
        .onAppear(perform: selectAvailableCardType)
        .onChange(of: viewModel.cards.map(\.isVirtual)) { _, _ in
            selectAvailableCardType()
        }
        .alert(item: $activeInfoAlert) { alert in
            Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private func selectAvailableCardType() {
        guard !viewModel.cards.isEmpty,
              !viewModel.cards.contains(where: { $0.isVirtual == (selectedCardType == .virtual) }),
              let firstCard = viewModel.cards.first else {
            return
        }
        selectedCardType = firstCard.isVirtual ? .virtual : .physical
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
                        .font(.system(size: 15, weight: selectedCardType == type ? .medium : .regular))
                        .foregroundStyle(selectedCardType == type ? .white : Color(white: 0.25))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background {
                            if selectedCardType == type {
                                Capsule().fill(AppColors.primary)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 2)
    }

    private func cardStack(for card: WalletCard) -> some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color(white: 0.47))
                .scaleEffect(x: 0.84, y: 1)
                .offset(y: -28)

            RoundedRectangle(cornerRadius: 28)
                .fill(Color(white: 0.57))
                .scaleEffect(x: 0.92, y: 1)
                .offset(y: -14)

            WalletCardView(card: card)
        }
        .padding(.horizontal, 14)
        .padding(.top, 28)
        .accessibilityElement(children: .contain)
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

            Divider().padding(.leading, 48)

            preferenceToggle(
                title: "Pagamentos por aproximação",
                iconName: "contactless",
                isOn: preferences.contactlessPayments
            ) { updated in
                var next = preferences
                next.contactlessPayments = updated
                Task { await viewModel.updatePreferences(next, for: card.id) }
            }

            Divider().padding(.leading, 48)

            preferenceToggle(
                title: "Saque terminal eletrônico",
                iconName: nil,
                systemImage: "banknote",
                isOn: preferences.atmWithdrawals
            ) { updated in
                var next = preferences
                next.atmWithdrawals = updated
                Task { await viewModel.updatePreferences(next, for: card.id) }
            }

            Divider().padding(.leading, 48)

            Button {
                activeInfoAlert = .pin
            } label: {
                settingsRow(
                    title: "Alterar PIN",
                    iconName: "login_key",
                    trailing: "chevron.right"
                )
            }
            .buttonStyle(.plain)

            Divider().padding(.leading, 48)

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
        .padding(.horizontal, 4)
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
        .tint(AppColors.primary)
        .frame(minHeight: 52)
        .padding(.horizontal, 4)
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
            .frame(width: 25, height: 25)
            .frame(width: 36)

            Text(title)
                .font(.system(size: 15))
                .foregroundStyle(Color(white: 0.22))
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            if let trailing {
                Image(systemName: trailing)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.gray)
            }
        }
        .frame(minHeight: 52)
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
