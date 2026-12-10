import SwiftUI

struct CardLimitView: View {
    @State private var viewModel: CardLimitViewModel
    private let onLimitSaved: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(wallet: WalletViewModel, onLimitSaved: @escaping () -> Void = {}) {
        self.onLimitSaved = onLimitSaved
        _viewModel = State(initialValue: CardLimitViewModel(wallet: wallet))
    }

    var body: some View {
        let cards = viewModel.wallet.cards
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Button {
                    viewModel.cancel()
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(AppColors.primary)
                        .frame(width: 32, height: 32)
                        .overlay(Circle().stroke(AppColors.primary, lineWidth: 2))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Voltar")

                HStack {
                    Text("Status renda")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Spacer()
                    Menu {
                        Button("Período anterior") { changePeriod(by: -5) }
                        Button("Próximo período") { changePeriod(by: 5) }
                    } label: {
                        HStack(spacing: 10) {
                            Text("\(viewModel.months.first?.title ?? "") - \(viewModel.months.last?.title ?? "")")
                            Image(systemName: "arrowtriangle.down.fill").font(.system(size: 9))
                        }
                        .font(.system(size: 12))
                        .foregroundStyle(Color(red: 0.38, green: 0.45, blue: 0.58))
                    }
                    .accessibilityLabel("Selecionar período")
                }

                PurchaseWaveChart(
                    months: viewModel.months,
                    levels: viewModel.waveLevels,
                    selectedMonth: viewModel.selectedMonth,
                    totalCents: viewModel.month?.totalCents ?? 0,
                    onSelect: { viewModel.selectedMonth = $0 }
                )
                .padding(.top, -12)
                .overlay(alignment: .bottom) {
                    Text(viewModel.month?.isSimulated == true ? "Simulação · valores fictícios" : "Compras consolidadas do mês")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .offset(y: 16)
                }

                Text("Limite do cartão")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
                    .padding(.leading, 10)
                    .padding(.top, 4)

                if cards.isEmpty {
                    ContentUnavailableView("Nenhum cartão cadastrado", systemImage: "creditcard")
                } else {
                    WalletCardCarousel(
                        cardCount: cards.count,
                        selectedIndex: Binding(
                            get: { viewModel.wallet.selectedCardIndex },
                            set: { viewModel.wallet.selectedCardIndex = $0 }
                        ),
                        showsPagination: false
                    ) { index in
                        limitCard(cards[index])
                    }
                    .id(cards.map(\.id))

                    HStack {
                        Text("Limite atual: \(formatted(viewModel.availableCents))")
                        Spacer(minLength: 4)
                        Text("Usado: \(formatted(viewModel.usedCents))")
                    }
                    .font(.system(size: 13))
                    .foregroundStyle(Color(white: 0.57))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                    limitEditor
                }

                HStack {
                    Button {
                        viewModel.cancel()
                        dismiss()
                    } label: {
                        Text("Cancelar")
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(AppColors.primary)
                            .background(Color(red: 0.96, green: 0.92, blue: 1), in: Capsule())
                    }
                    Spacer(minLength: 32)
                    Button {
                        Task {
                            if await viewModel.save() {
                                onLimitSaved()
                                dismiss()
                            }
                        }
                    } label: {
                        Text(viewModel.isSaving ? "Salvando…" : "Salvar")
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(.white)
                            .background(AppColors.primary, in: Capsule())
                    }
                    .disabled(!viewModel.canSave)
                    .opacity(viewModel.canSave ? 1 : 0.5)
                }
                .font(.system(size: 17, weight: .bold))
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                .padding(.top, 14)
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)
            .padding(.bottom, 40)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
            .disabled(viewModel.isSaving)
        }
        .background(.white)
        .scrollIndicators(.hidden)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .alert("Nubo", isPresented: Binding(
            get: { viewModel.wallet.errorMessage != nil },
            set: { if !$0 { viewModel.wallet.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { viewModel.wallet.errorMessage = nil }
        } message: {
            Text(viewModel.wallet.errorMessage ?? "")
        }
    }

    private var limitEditor: some View {
        VStack(spacing: 0) {
            Text("Novo limite do cartão")
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.57))
            AnimatedLimitSlider(cents: Binding(
                get: { Double(viewModel.proposedCents) },
                set: { viewModel.propose($0) }
            ))
            HStack {
                Text("R$ 1,00")
                Spacer()
                Text("R$ 50.000,00")
            }
            .font(.system(size: 10))
            .foregroundStyle(AppColors.textPrimary.opacity(0.75))
            .padding(.horizontal, 14)
            Text(formatted(viewModel.proposedCents))
                .font(.system(size: 18))
                .foregroundStyle(Color(white: 0.57))
                .padding(.horizontal, 18)
                .padding(.vertical, 4)
                .background(Color(white: 0.98), in: Capsule())
                .padding(.top, 8)
                .contentTransition(.numericText())
            if viewModel.proposedCents < viewModel.usedCents {
                Text("O novo limite deve cobrir o valor já utilizado.")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, 14)
    }

    private func limitCard(_ card: WalletCard) -> some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color(white: 0.43))
                .scaleEffect(x: 0.84, y: 1)
                .offset(y: -26)
            RoundedRectangle(cornerRadius: 28)
                .fill(Color(white: 0.55))
                .scaleEffect(x: 0.93, y: 1)
                .offset(y: -13)
            WalletCardView(card: card, usesLimitArtwork: true)
        }
        .padding(.top, 28)
        .padding(.bottom, 8)
    }

    private func formatted(_ cents: Int) -> String {
        Money.format(Money.amount(fromCents: cents))
    }

    private func changePeriod(by offset: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.45)) {
            viewModel.changePeriod(by: offset)
        }
    }
}

#if DEBUG
#Preview {
    CardLimitPreview()
}

private struct CardLimitPreview: View {
    @State private var wallet = WalletViewModel(
        repository: MockWalletCardRepository(),
        transactionRepository: CardLimitPreviewTransactions()
    )

    var body: some View {
        NavigationStack { CardLimitView(wallet: wallet) }
            .task { await wallet.loadCards() }
    }
}

private actor CardLimitPreviewTransactions: TransactionRepository {
    func fetchTransactions(limit: Int?) async throws -> [WalletTransaction] {
        let calendar = Calendar.current
        let anchor = calendar.dateInterval(of: .month, for: .now)?.start ?? .now
        let values = [
            [90, 140, 200, 50, 80], [200, 500, 300, 200, 500],
            [300, 700, 550, 250, 300], [900, 300, 600, 450, 550],
            [200, 600, 1100, 100, 700]
        ]
        return values.enumerated().flatMap { monthIndex, amounts in
            amounts.enumerated().compactMap { week, amount -> WalletTransaction? in
                guard let month = calendar.date(byAdding: .month, value: monthIndex - 2, to: anchor),
                      let date = calendar.date(byAdding: .day, value: week * 7, to: month) else { return nil }
                return WalletTransaction(
                    id: "preview-\(monthIndex)-\(week)", merchant: "Compra", detail: "",
                    amount: Decimal(amount), direction: .expense, category: "Compras",
                    iconName: nil, logoDomain: nil, date: date, cardID: "visa-001"
                )
            }
        }
    }

    func fetchTransactions(from start: Date, to end: Date) async throws -> [WalletTransaction] {
        try await fetchTransactions(limit: nil).filter { $0.date >= start && $0.date < end }
    }

    func addTransaction(_ draft: NewTransaction) async throws -> WalletTransaction {
        throw WalletDatabaseError.invalidInput("Dados exclusivos do Preview.")
    }

    func monthlySummary(year: Int) async throws -> [MonthlyTotal] { [] }
}
#endif
