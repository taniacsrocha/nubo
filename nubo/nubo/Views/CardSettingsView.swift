import SwiftUI

struct CardSettingsView: View {
    let viewModel: WalletViewModel
    let onBack: () -> Void

    @State private var selectedCardType: CardType = .physical
    @State private var expandedSettingsCardIDs: Set<String> = []
    @State private var activeInfoAlert: CardSettingsAlert?
    @State private var isAddCardPresented = false
    @State private var pendingConfirmation: WalletCardConfirmation?
    @State private var cardConfirmation: WalletCardConfirmation?
    @State private var requestNotice: CardRequestNotice?
    @State private var detailCard: WalletCard?
    @State private var pendingDeletionNotice = false
    @State private var updatingBlockCardIDs: Set<String> = []

    private var selectedCards: [WalletCard] {
        viewModel.cards.filter { $0.isVirtual == (selectedCardType == .virtual) }
    }

    private var activeCard: WalletCard? {
        selectedCards.first(where: { $0.id == viewModel.selectedCardID }) ?? selectedCards.first
    }

    private var carouselSelection: Binding<Int> {
        Binding(
            get: {
                selectedCards.firstIndex(where: { $0.id == viewModel.selectedCardID }) ?? 0
            },
            set: { index in
                let cards = selectedCards
                guard cards.indices.contains(index),
                      let walletIndex = viewModel.cards.firstIndex(where: { $0.id == cards[index].id }) else {
                    return
                }
                viewModel.selectedCardIndex = walletIndex
            }
        )
    }

    private func synchronizeSelection() {
        guard let card = activeCard,
              let index = viewModel.cards.firstIndex(where: { $0.id == card.id }) else { return }
        viewModel.selectedCardIndex = index
    }

    private var physicalCardCount: Int {
        viewModel.cards.filter { !$0.isVirtual }.count
    }

    private var virtualCardCount: Int {
        viewModel.cards.filter(\.isVirtual).count
    }

    var body: some View {
        // Keep the collection captured by each carousel render immutable while
        // SwiftUI removes the old view after deleting its selected card.
        let carouselCards = selectedCards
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
                        isAddCardPresented = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(AppColors.primary)
                            .frame(width: 22, height: 22)
                            .background(Color.gray.opacity(0.07), in: Circle())
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Adicionar cartão")
                }

                cardTypeSelector

                if viewModel.isLoading && viewModel.cards.isEmpty {
                    ProgressView("Carregando cartões...")
                        .frame(maxWidth: .infinity, minHeight: 240)
                } else if let card = activeCard {
                    VStack(spacing: 18) {
                        WalletCardCarousel(
                            cardCount: carouselCards.count,
                            selectedIndex: carouselSelection,
                            showsPagination: false
                        ) { index in
                            cardStack(for: carouselCards[index])
                        }
                        .id(carouselCards.map(\.id))

                        Button {
                            detailCard = card
                        } label: {
                            HStack(spacing: 12) {
                                Text("Ver detalhes")
                                Image(systemName: "arrow.right")
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .frame(height: 38)
                            .background(AppColors.primary, in: Capsule())
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)

                        Text("Configuração cartão")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Color(white: 0.21))
                            .padding(.top, 4)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        settingsDisclosure(for: card)
                        if expandedSettingsCardIDs.contains(card.id) {
                            settingsPanel(for: card)
                        }
                    }
                    .padding(.bottom, 12)
                } else {
                    ContentUnavailableView(
                        selectedCardType == .physical ? "Nenhum cartão físico" : "Nenhum cartão virtual",
                        systemImage: "creditcard",
                        description: Text("Seus cartões aparecerão aqui.")
                    )
                    .frame(minHeight: 230)
                }

                GeometryReader { geometry in
                    Button {
                        Task {
                            let selectedCard = activeCard
                            let brand = selectedCard.flatMap {
                                CardBrand(rawValue: $0.type.lowercased())
                            } ?? .visa
                            if let confirmation = await viewModel.requestPhysicalCard(
                                brand: brand,
                                holderName: selectedCard?.name
                            ) {
                                selectedCardType = .physical
                                requestNotice = CardRequestNotice(isVirtual: confirmation.isVirtual)
                                cardConfirmation = confirmation
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            if viewModel.isRequestingPhysicalCard {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "creditcard.fill")
                            }
                            Text(viewModel.isRequestingPhysicalCard ? "Solicitando..." : "Solicitar cartão")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: (geometry.size.width - 4) / 2, height: 44)
                        .background(AppColors.primary, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isRequestingPhysicalCard)
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 44)
                .padding(.top, 4)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 30)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .modifier(CardRequestNoticeModifier(notice: $requestNotice))
        .scrollIndicators(.hidden)
        .background(.white)
        .onAppear {
            selectAvailableCardType()
            synchronizeSelection()
        }
        .onChange(of: viewModel.cards) { _, _ in
            selectAvailableCardType()
            synchronizeSelection()
        }
        .onChange(of: selectedCardType) { _, _ in
            synchronizeSelection()
        }
        .sheet(isPresented: $isAddCardPresented, onDismiss: presentPendingConfirmation) {
            AddWalletCardSheet(
                isVirtual: selectedCardType == .virtual,
                defaultBrand: activeCard.flatMap {
                    CardBrand(rawValue: $0.type.lowercased())
                } ?? .visa,
                isSaving: viewModel.isSavingCard
            ) { draft in
                Task {
                    guard let card = await viewModel.addCard(draft) else { return }
                    pendingConfirmation = WalletCardConfirmation(card: card, fullNumber: draft.number)
                    isAddCardPresented = false
                }
            }
            .presentationDetents([.large])
        }
        .navigationDestination(item: $detailCard) { card in
            CardDetailsView(card: card, viewModel: viewModel) {
                pendingDeletionNotice = true
            }
        }
        .onChange(of: detailCard) { _, card in
            if card == nil, pendingDeletionNotice {
                pendingDeletionNotice = false
                requestNotice = .deleted
            }
        }
        .navigationDestination(item: $cardConfirmation) { confirmation in
            YourCardView(confirmation: confirmation, requestNotice: $requestNotice)
        }
        .alert(item: $activeInfoAlert) { alert in
            Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private func presentPendingConfirmation() {
        guard let pendingConfirmation else { return }
        requestNotice = CardRequestNotice(isVirtual: pendingConfirmation.isVirtual)
        cardConfirmation = pendingConfirmation
        self.pendingConfirmation = nil
    }

    private func selectAvailableCardType() {
        guard !viewModel.cards.isEmpty,
              !viewModel.cards.contains(where: { $0.isVirtual == (selectedCardType == .virtual) }),
              let firstCard = viewModel.cards.first else {
            return
        }
        selectedCardType = firstCard.isVirtual ? .virtual : .physical
    }

    private func settingsDisclosure(for card: WalletCard) -> some View {
        let isExpanded = expandedSettingsCardIDs.contains(card.id)

        return Button {
            if isExpanded {
                expandedSettingsCardIDs.remove(card.id)
            } else {
                expandedSettingsCardIDs.insert(card.id)
            }
        } label: {
            HStack {
                Spacer()
                Text(isExpanded ? "Ver menos" : "Ver mais")
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
            }
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(AppColors.primary)
            .frame(minHeight: 36)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 32, height: 32)
                    .background(.white, in: Circle())
                    .overlay(Circle().stroke(AppColors.primary, lineWidth: 1.5))
                    .frame(width: 44, height: 44)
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

            WalletCardView(card: card, usesSettingsArtwork: true)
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
                title: "Pagamentos por\naproximação",
                iconName: "settings_contactless",
                isOn: preferences.contactlessPayments
            ) { updated in
                var next = preferences
                next.contactlessPayments = updated
                Task { await viewModel.updatePreferences(next, for: card.id) }
            }

            Divider().padding(.leading, 48)

            preferenceToggle(
                title: "Saque terminal\neletrônico",
                iconName: "settings_cash",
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
                    iconName: nil,
                    systemImage: "rectangle.and.pencil.and.ellipsis",
                    trailing: "chevron.right"
                )
            }
            .buttonStyle(.plain)

            Divider().padding(.leading, 48)

            Button {
                var next = preferences
                guard !updatingBlockCardIDs.contains(card.id) else { return }
                next.isBlocked.toggle()
                updatingBlockCardIDs.insert(card.id)
                Task {
                    defer { updatingBlockCardIDs.remove(card.id) }
                    if await viewModel.updatePreferences(next, for: card.id) {
                        requestNotice = CardRequestNotice(isBlocked: next.isBlocked)
                    }
                }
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
        .disabled(updatingBlockCardIDs.contains(card.id))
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
        .toggleStyle(CardPreferenceToggleStyle())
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
    case pin

    var id: String { "pin" }

    var title: String {
        switch self {
        case .pin: "Alterar senha"
        }
    }

    var message: String {
        switch self {
        case .pin: "A alteração da senha ficará disponível quando o serviço bancário for integrado."
        }
    }
}

private struct CardPreferenceToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                ZStack {
                    if configuration.isOn {
                        Image("settings_toggle_on")
                            .resizable()
                            .scaledToFit()
                    } else {
                        Capsule()
                            .fill(Color(white: 0.78))
                        Circle()
                            .fill(.white)
                            .padding(2)
                            .frame(width: 28)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Circle()
                            .stroke(Color(white: 0.7), lineWidth: 1)
                            .frame(width: 8, height: 8)
                            .padding(.trailing, 9)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .frame(width: 64, height: 28)
                .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(configuration.isOn ? "Ativado" : "Desativado")
    }
}

#Preview("Meus cartões") {
    CardSettingsPreview()
}

private struct CardSettingsPreview: View {
    @State private var viewModel = WalletViewModel(repository: MockWalletCardRepository())

    var body: some View {
        NavigationStack {
            CardSettingsView(viewModel: viewModel, onBack: {})
        }
        .task { await viewModel.loadCards() }
    }
}
