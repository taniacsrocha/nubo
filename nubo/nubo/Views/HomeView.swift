import SwiftUI

struct HomeView: View {
    @State private var viewModel: WalletViewModel
    @State private var selectedTab: HomeTab = .home
    @State private var isShowingPurchases = false

    @MainActor
    init(repository: (any WalletCardRepository)? = nil) {
        if let repository {
            _viewModel = State(initialValue: WalletViewModel(repository: repository))
        } else {
            let repositories = AppDatabase.shared.repositories
            let persistentRepository = CardGenrWalletCardRepository(
                cardRepository: repositories.cards,
                sessionRepository: repositories.session
            )
            _viewModel = State(initialValue: WalletViewModel(repository: persistentRepository))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .home:
                    HomeDashboardView(
                        viewModel: viewModel,
                        onShowCards: { selectedTab = .cards },
                        onShowPurchases: { isShowingPurchases = true }
                    )
                case .cards:
                    CardSettingsView(viewModel: viewModel) {
                        selectedTab = .home
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HomeTabBar(selection: $selectedTab)
        }
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $isShowingPurchases) {
            PurchasesView()
        }
        .task {
            if !viewModel.hasLoaded {
                await viewModel.loadCards()
            }
        }
        .onChange(of: selectedTab) { _, tab in
            if tab == .cards {
                Task { await viewModel.loadCards() }
            }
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

    var body: some View {
        ZStack(alignment: .top) {
            AppColors.primary
            HomeTabBarNotch()
                .fill(.white)
                .frame(height: 18)

            HStack(alignment: .center) {
                tabButton(.home, image: "wallet-2", label: "Início")
                    .frame(maxWidth: .infinity)
                chartIcon
                    .frame(maxWidth: .infinity)
                Color.clear.frame(maxWidth: .infinity)
                Image("currency_exchange")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
                    .frame(maxWidth: .infinity)
                tabButton(.cards, image: "setting", label: "Configurações")
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 12)
            .padding(.top, 21)

            Button {
                selection = .cards
            } label: {
                Image("payment")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(AppColors.primary, in: Circle())
                    .overlay(Circle().stroke(Color(red: 0.72, green: 0.16, blue: 0.95), lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .offset(y: -16)
            .accessibilityLabel("Meus cartões")
        }
        .frame(height: 48)
        .background(AppColors.primary.ignoresSafeArea(edges: .bottom))
    }

    private func tabButton(_ tab: HomeTab, image: String, label: String) -> some View {
        Button {
            selection = tab
        } label: {
            Image(image)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(.white)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var chartIcon: some View {
        HStack(alignment: .bottom, spacing: 3) {
            Capsule().frame(width: 3, height: 8)
            Capsule().frame(width: 3, height: 13)
            Capsule().frame(width: 3, height: 9)
        }
        .foregroundStyle(.white)
        .frame(width: 24, height: 24)
        .overlay {
            RoundedRectangle(cornerRadius: 7)
                .stroke(.white, lineWidth: 1.8)
                .frame(width: 20, height: 22)
        }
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
    let onShowCards: () -> Void
    let onShowPurchases: () -> Void
    @State private var selectedCardIndex = 0

    private var selectedCard: WalletCard? {
        guard viewModel.cards.indices.contains(selectedCardIndex) else { return nil }
        return viewModel.cards[selectedCardIndex]
    }

    private var selectedSnapshot: HomeCardSnapshot {
        HomeCardSnapshot.samples[selectedCardIndex % HomeCardSnapshot.samples.count]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack(spacing: 9) {
                    Text("Wallet")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(Color(red: 0.075, green: 0.004, blue: 0.22))
                    Text("Active")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(.gray.opacity(0.55))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 9)

                balanceCard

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

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image("login_profile")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 38, height: 38)
                    .padding(3)
                    .background(.white, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Good afternoon")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.68))
                    Text(selectedCard?.name ?? "Ítalo Rocha")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                    if let selectedCard {
                        Text("\(selectedCard.displayBrand) •••• \(selectedCard.lastFourDigits)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.white.opacity(0.78))
                    }
                }
                Spacer()
                VStack(spacing: 2) {
                    Button {
                        moveSelectedCard(by: -1)
                    } label: {
                        Image("home_arrow_top")
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 13, height: 10)
                            .frame(width: 38, height: 22)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Cartão anterior")

                    Button {
                        moveSelectedCard(by: 1)
                    } label: {
                        Image("home_arrow_bottom")
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 13, height: 10)
                            .frame(width: 38, height: 22)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Próximo cartão")
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 46)
                .background(.white.opacity(0.2), in: Capsule())
                .disabled(viewModel.cards.count < 2)
                .opacity(viewModel.cards.count < 2 ? 0.55 : 1)
            }
            .padding(.bottom, 50)

            Text("Saldo disponível")
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.8))

            HStack(alignment: .bottom) {
                Text(selectedSnapshot.balance)
                    .font(.system(size: 31, weight: .bold, design: .rounded))
                Spacer()
                Text("+14.35%")
                    .font(.subheadline.weight(.bold))
                    .padding(.bottom, 4)
            }
            .padding(.top, 8)
            .foregroundStyle(.white)

            HStack(spacing: 0) {
                quickAction("Transferências", image: "transferencias")
                quickAction("Pagamentos", image: "pagamentos")
                quickAction("Compras", image: "compras", onTap: onShowPurchases)
                quickAction("Novo cartão", image: "novo_cartao", onTap: onShowCards)
            }
            .padding(.top, 34)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 27)
        .background {
            GeometryReader { geometry in
                ZStack(alignment: .topLeading) {
                    AppColors.primary
                    Image("grafico_home")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: geometry.size.width * 0.63,
                            height: geometry.size.width * 0.594
                        )
                        .opacity(0.55)
                        .offset(x: geometry.size.width * 0.31, y: -4)
                }
                .clipShape(RoundedRectangle(cornerRadius: 29))
            }
        }
    }

    private func moveSelectedCard(by offset: Int) {
        let cardCount = viewModel.cards.count
        guard cardCount > 1 else { return }
        selectedCardIndex = (selectedCardIndex + offset + cardCount) % cardCount
    }

    @ViewBuilder
    private func quickAction(_ title: String, image: String, onTap: (() -> Void)? = nil) -> some View {
        if let onTap {
            Button(action: onTap) {
                quickActionContent(title, image: image)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
        } else {
            quickActionContent(title, image: image)
                .frame(maxWidth: .infinity)
        }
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
                Button(action: onShowPurchases) {
                    Text("Ver tudo")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            ForEach(selectedSnapshot.transactions) { transaction in
                TransactionRow(
                    merchant: transaction.merchant,
                    detail: transaction.detail,
                    amount: transaction.amount,
                    image: transaction.image
                )
            }
        }
        .padding(.top, 2)
    }
}

private struct HomeCardSnapshot {
    let balance: String
    let transactions: [HomeTransaction]

    static let samples = [
        HomeCardSnapshot(
            balance: "R$ 8.640,00",
            transactions: [
                HomeTransaction(merchant: "Netflix", detail: "Month subscription", amount: "R$ 12,00", image: "netflix"),
                HomeTransaction(merchant: "Paypal", detail: "Tax", amount: "R$ 10,00", image: "paypal_logo"),
                HomeTransaction(merchant: "Paylater", detail: "Buy item", amount: "R$ 2,00", image: "paylater")
            ]
        ),
        HomeCardSnapshot(
            balance: "R$ 3.275,50",
            transactions: [
                HomeTransaction(merchant: "Netflix", detail: "Month subscription", amount: "R$ 39,90", image: "netflix"),
                HomeTransaction(merchant: "Paypal", detail: "Tax", amount: "R$ 24,50", image: "paypal_logo"),
                HomeTransaction(merchant: "Paylater", detail: "Buy item", amount: "R$ 7,99", image: "paylater")
            ]
        )
    ]
}

private struct HomeTransaction: Identifiable {
    let merchant: String
    let detail: String
    let amount: String
    let image: String

    var id: String { merchant }
}

private struct TransactionRow: View {
    let merchant: String
    let detail: String
    let amount: String
    let image: String

    var body: some View {
        HStack(spacing: 12) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 14))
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
        HomeView()
    }
}
