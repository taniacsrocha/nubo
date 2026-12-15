import SwiftUI

struct HomeView: View {
    @State private var viewModel: WalletViewModel
    @State private var userProfile = UserProfileViewModel(repository: AppDatabase.shared.repositories.session)
    @State private var selectedTab: HomeTab = .home
    @State private var initialHomeCardID: String?
    @State private var isShowingPurchases = false
    @State private var isShowingPayments = false
    @State private var isShowingIncome = false
    @State private var cardNotice: CardRequestNotice?
    private let onSignOut: () -> Void

    @MainActor
    init(
        repository: (any WalletCardRepository)? = nil,
        cardManagingRepository: (any WalletCardManaging)? = nil,
        transactionRepository: (any TransactionRepository)? = nil,
        cardRequestRepository: (any CardRequestRepository)? = nil,
        onSignOut: @escaping () -> Void = {}
    ) {
        self.onSignOut = onSignOut
        if let repository {
            _viewModel = State(initialValue: WalletViewModel(
                repository: repository,
                cardManagingRepository: cardManagingRepository,
                transactionRepository: transactionRepository,
                cardRequestRepository: cardRequestRepository
            ))
        } else {
            let repositories = AppDatabase.shared.repositories
            let persistentRepository = CardGenrWalletCardRepository(
                cardRepository: repositories.cards,
                sessionRepository: repositories.session
            )
            _viewModel = State(initialValue: WalletViewModel(
                repository: persistentRepository,
                cardManagingRepository: cardManagingRepository ?? repositories.cards,
                transactionRepository: transactionRepository ?? repositories.transactions,
                cardRequestRepository: cardRequestRepository ?? repositories.cardRequests
            ))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .home:
                    HomeDashboardView(
                        viewModel: viewModel,
                        userProfile: userProfile,
                        initialCardID: initialHomeCardID,
                        onShowCards: { selectedTab = .cards },
                        onShowPurchases: { isShowingPurchases = true },
                        onShowPayments: { isShowingPayments = true },
                        onShowIncome: { isShowingIncome = true }
                    )
                case .cards:
                    CardSettingsView(viewModel: viewModel) {
                        selectedTab = .home
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HomeTabBar(selection: $selectedTab, wallet: viewModel, userProfile: userProfile, onLimitSaved: { cardNotice = .limitUpdated }, onShowTransactions: { isShowingPurchases = true }, onSignOut: onSignOut)
        }
        .modifier(CardRequestNoticeModifier(notice: $cardNotice))
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $isShowingPurchases) {
            PurchasesView(
                transactions: viewModel.transactions(for: viewModel.selectedCardID),
                cardLabel: viewModel.cards.first { $0.id == viewModel.selectedCardID }?.displayBrand
            )
        }
        .navigationDestination(isPresented: $isShowingPayments) {
            PaymentsView()
        }
        .navigationDestination(isPresented: $isShowingIncome) {
            CardLimitView(wallet: viewModel, onLimitSaved: { cardNotice = .limitUpdated })
        }
        .task {
            await userProfile.load()
            if !viewModel.hasLoaded {
                await viewModel.loadCards()
            }
            if initialHomeCardID == nil {
                initialHomeCardID = viewModel.selectedCardID
            }
        }
        .onChange(of: selectedTab) { _, _ in
            Task { await viewModel.loadCards() }
        }
        .alert(
            "Nubo",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

private enum HomeTab {
    case home
    case cards
}

private struct HomeTabBar: View {
    @Binding var selection: HomeTab
    let wallet: WalletViewModel
    let userProfile: UserProfileViewModel
    let onLimitSaved: () -> Void
    let onShowTransactions: () -> Void
    let onSignOut: () -> Void

    @State private var highlightedIndex: Int?
    @Namespace private var tabAnimation
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let iconSize: CGFloat = 24

    private var selectionAnimation: Animation? {
        reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.75)
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppColors.primary
            HomeTabBarNotch()
                .fill(.white)
                .frame(height: 18)

            HStack(alignment: .center) {
                Button {
                    highlight(0)
                    selection = .home
                } label: {
                    tabIcon(index: 0) {
                        assetIcon("wallet-2", size: iconSize * 28 / 24)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Início")
                .accessibilityAddTraits(highlightedIndex == 0 ? .isSelected : [])
                .frame(maxWidth: .infinity)

                NavigationLink {
                    CardLimitView(wallet: wallet, onLimitSaved: onLimitSaved)
                } label: {
                    tabIcon(index: 1) {
                        chartIcon
                    }
                }
                .simultaneousGesture(TapGesture().onEnded { highlight(1) })
                .buttonStyle(.plain)
                .accessibilityLabel("Status renda e limite do cartão")
                .accessibilityAddTraits(highlightedIndex == 1 ? .isSelected : [])
                .frame(maxWidth: .infinity)

                Color.clear.frame(maxWidth: .infinity)

                Button {
                    highlight(3)
                    onShowTransactions()
                } label: {
                    tabIcon(index: 3) {
                        assetIcon("currency_exchange", size: iconSize)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Transações")
                .accessibilityAddTraits(highlightedIndex == 3 ? .isSelected : [])
                .frame(maxWidth: .infinity)

                NavigationLink {
                    AccountSettingsView(userProfile: userProfile, onSignOut: onSignOut)
                } label: {
                    tabIcon(index: 4) {
                        assetIcon("setting", size: iconSize * 28 / 26)
                    }
                }
                .simultaneousGesture(TapGesture().onEnded { highlight(4) })
                .buttonStyle(.plain)
                .accessibilityLabel("Configurações")
                .accessibilityAddTraits(highlightedIndex == 4 ? .isSelected : [])
                .frame(maxWidth: .infinity)
            }
            .frame(height: 44)
            .padding(.horizontal, 12)
            .padding(.top, 11)

            Button {
                highlight(2)
                selection = .cards
            } label: {
                tabIcon(index: 2) {
                    assetIcon("payment", size: iconSize)
                }
                .frame(width: 52, height: 52)
                .background(AppColors.primary, in: Circle())
                .overlay(Circle().stroke(Color(red: 0.72, green: 0.16, blue: 0.95), lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .offset(y: -16)
            .accessibilityLabel("Meus cartões")
            .accessibilityAddTraits(highlightedIndex == 2 ? .isSelected : [])
        }
        .frame(height: 48)
        .background(AppColors.primary.ignoresSafeArea(edges: .bottom))
        .onAppear {
            // Restore the visible tab after a pushed screen is dismissed.
            // Keep the initial menu unselected until the first interaction.
            if highlightedIndex != nil {
                highlight(selection == .home ? 0 : 2)
            }
        }
        .onChange(of: selection) { _, tab in
            highlight(tab == .home ? 0 : 2)
        }
    }

    private func highlight(_ index: Int) {
        withAnimation(selectionAnimation) {
            highlightedIndex = index
        }
    }

    private func tabIcon<Icon: View>(
        index: Int,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        ZStack {
            if highlightedIndex == index {
                Circle()
                    .fill(.white)
                    .matchedGeometryEffect(id: "selectedTabIndicator", in: tabAnimation)
            }
            icon()
                .foregroundStyle(highlightedIndex == index ? AppColors.primary : .white)
        }
        .frame(width: 44, height: 44)
        .contentShape(Circle())
    }

    private func assetIcon(_ image: String, size: CGFloat) -> some View {
        Image(image)
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .frame(width: size, height: size)
            .frame(width: iconSize, height: iconSize)
    }

    private var chartIcon: some View {
        HStack(alignment: .bottom, spacing: 3) {
            Capsule().frame(width: 3, height: 8)
            Capsule().frame(width: 3, height: 13)
            Capsule().frame(width: 3, height: 9)
        }
        .frame(width: iconSize, height: iconSize)
        .overlay {
            RoundedRectangle(cornerRadius: 7)
                .stroke(lineWidth: 1.8)
                .frame(width: 20, height: 22)
        }
        .scaleEffect(iconSize / 22)
        .accessibilityHidden(true)
    }
}

private struct HomeTabBarNotch: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let curveStart = rect.width * 0.25
        let curveEnd = rect.width * 0.75
        let curveDepth = rect.height

        path.move(to: CGPoint(x: curveStart, y: 0))
        path.addLine(to: CGPoint(x: curveEnd, y: 0))
        path.addCurve(
            to: CGPoint(x: curveStart, y: 0),
            control1: CGPoint(x: rect.width * 0.61, y: curveDepth),
            control2: CGPoint(x: rect.width * 0.39, y: curveDepth)
        )
        path.closeSubpath()
        return path
    }
}

private struct HomeDashboardView: View {
    let viewModel: WalletViewModel
    let userProfile: UserProfileViewModel
    let initialCardID: String?
    let onShowCards: () -> Void
    let onShowPurchases: () -> Void
    let onShowPayments: () -> Void
    let onShowIncome: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack(spacing: 9) {
                    Text("Nubo")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(Color(red: 0.075, green: 0.004, blue: 0.22))
                    Text("Wallet")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(.gray.opacity(0.55))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 9)

                carouselSection

                transactionsSection
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(.white)
        .scrollIndicators(.hidden)
        .refreshable {
            await viewModel.loadCards()
        }
    }

    private var carouselSection: some View {
        let cards = viewModel.cards
        return VStack(spacing: 10) {
            if cards.isEmpty {
                balanceCard(card: nil)
            } else {
                WalletCardCarousel(
                    cardCount: cards.count,
                    selectedIndex: Binding(
                        get: { viewModel.selectedCardIndex },
                        set: { viewModel.selectedCardIndex = $0 }
                    )
                ) { index in
                    balanceCard(
                        card: cards[index]
                    )
                }
                // A new collection invalidates any in-flight transition, even after reordering.
                .id(cards.map(\.id))
            }

        }
    }

    private func balanceCard(card: WalletCard?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 10) {
                ProfileAvatarView(image: userProfile.avatar, size: 38)
                    .padding(3)
                    .background(.white, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    TimelineView(.periodic(from: .now, by: 60)) { context in
                        Text(BrasiliaGreeting.message(at: context.date))
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    Text(userProfile.displayName)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(card.map { "\($0.displayBrand) •••• \($0.lastFourDigits)" } ?? " ")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.78))
                        .lineLimit(1)
                        .accessibilityHidden(card == nil)
                    if let card {
                        Text(WalletCardAppearance(cardID: card.id).productName)
                            .font(.subheadline.weight(.semibold))
                            .italic()
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let card {
                    HomeCardBrand(brand: card.type, displayName: card.displayBrand)
                        .frame(width: 58, height: 32, alignment: .topTrailing)
                }
            }
            .padding(.bottom, 24)
            .allowsHitTesting(false)

            Text("Limite do cartão")
                .allowsHitTesting(false)
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.8))

            HStack(alignment: .bottom) {
                Text(card.map {
                    Money.format(Money.amount(fromCents: $0.creditLimitCents))
                } ?? "—")
                    .font(.system(size: 31, weight: .bold, design: .rounded))
            }
            .padding(.top, 8)
            .foregroundStyle(.white)
            .allowsHitTesting(false)

            if let card {
                HomeCreditUsageBar(fraction: viewModel.creditUsageFraction(for: card))
                    .id(card.id)
                    .padding(.top, 18)
            }

            HStack(spacing: 0) {
                quickAction("Transferências", image: "transferencias", onTap: onShowIncome)
                quickAction("Pagamentos", image: "pagamentos", onTap: onShowPayments)
                quickAction("Compras", image: "compras", onTap: onShowPurchases)
                quickAction("Novo cartão", image: "novo_cartao", onTap: onShowCards)
            }
            .padding(.top, 34)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 27)
        .background {
            Group {
                if card == nil || card?.id == initialCardID {
                    HomeDefaultCardBackground()
                } else {
                    WalletCardBackground(cardID: card?.id ?? "empty-wallet")
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 29))
        }
    }

    private func quickAction(_ title: String, image: String, onTap: (() -> Void)? = nil) -> some View {
        Button {
            onTap?()
        } label: {
            quickActionContent(title, image: image)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func quickActionContent(_ title: String, image: String) -> some View {
        VStack(spacing: 10) {
            Image(image)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundStyle(Color(red: 0.22, green: 0.08, blue: 0.39))
                .frame(
                    width: image == "novo_cartao" ? 48 : 24,
                    height: image == "novo_cartao" ? 48 : 24
                )
                .frame(width: 48, height: 48)
            .background(.white, in: Circle())

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Transações")
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                Button {
                    onShowPurchases()
                } label: {
                    Text("Ver tudo")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            let transactions = viewModel.transactions(for: viewModel.selectedCardID)
            if transactions.isEmpty {
                Text("Nenhuma transação registrada neste cartão.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            } else {
                ForEach(Array(transactions.prefix(4))) { transaction in
                    TransactionRow(
                        merchant: transaction.merchant,
                        detail: transaction.category,
                        amount: "\(transaction.direction == .expense ? "– " : "+ ")\(Money.format(transaction.amount))",
                        image: transaction.iconName,
                        logoDomain: transaction.logoDomain
                    )
                }
            }
        }
        .padding(.top, 2)
    }
}

// Brasília time is independent of the device's selected time zone.
nonisolated enum BrasiliaGreeting {
    static func message(at date: Date) -> LocalizedStringResource {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
        switch calendar.component(.hour, from: date) {
        case 5..<12: return "Bom dia"
        case 12..<18: return "Boa tarde"
        default: return "Boa noite"
        }
    }
}

private struct HomeCardBrand: View {
    let brand: String
    let displayName: String

    var body: some View {
        Group {
            switch brand.lowercased() {
            case "visa":
                Image("visa_logo")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundStyle(.white)
            case "mastercard":
                Image("mastercard_logo")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundStyle(.white)
            default:
                Text(displayName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.trailing)
            }
        }
        .accessibilityLabel(displayName)
    }
}

private struct HomeCreditUsageBar: View {
    let fraction: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var displayedFraction = 0.0

    private var percentage: String {
        fraction.formatted(.percent.precision(.fractionLength(0)).locale(Locale(identifier: "pt_BR")))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geometry in
                Capsule()
                    .fill(.white.opacity(0.3))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(.white)
                            .frame(width: geometry.size.width * displayedFraction)
                    }
            }
            .frame(height: 8)
            .accessibilityHidden(true)

            Text("\(percentage) do limite utilizado")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .combine)
        .task {
            await Task.yield()
            updateProgress()
        }
        .onChange(of: fraction) { _, _ in
            updateProgress()
        }
    }

    private func updateProgress() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.7)) {
            displayedFraction = fraction
        }
    }
}

private struct TransactionRow: View {
    let merchant: String
    let detail: String
    let amount: String
    let image: String?
    let logoDomain: String?

    var body: some View {
        HStack(spacing: 12) {
            TransactionMerchantLogo(domain: logoDomain, assetName: image)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(merchant)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.black)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.gray.opacity(0.65))
            }
            Spacer()
            Text(amount)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.black)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        HomeView(repository: MockWalletCardRepository())
    }
}
