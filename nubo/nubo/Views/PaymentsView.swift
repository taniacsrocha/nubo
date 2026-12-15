import SwiftUI

struct PaymentsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFilter: PaymentHistoryFilter = .all
    @State private var selectedMonth: DemoPaymentMonth = .december

    var body: some View {
        let overview = PaymentMonthOverview(month: selectedMonth, payments: DemoPayment.examples)
        let payments = overview.payments
        let history = payments.filter { selectedFilter.includes($0) }
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(AppColors.primary)
                        .frame(width: 32, height: 32)
                        .overlay(Circle().stroke(AppColors.primary, lineWidth: 2))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Voltar")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Pagamentos")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("Dados fictícios para demonstração")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                PaymentMonthSummary(overview: overview, selectedMonth: $selectedMonth)

                if let next = payments.first(where: { $0.pending }) {
                    NextDemoPayment(payment: next)
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text("Histórico de pagamentos")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)

                    HStack(spacing: 10) {
                        ForEach(PaymentHistoryFilter.allCases) { filter in
                            Button {
                                selectedFilter = filter
                            } label: {
                                Text(filter.rawValue)
                                    .font(.system(size: 14))
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .foregroundStyle(selectedFilter == filter ? .white : AppColors.primary)
                                    .background(selectedFilter == filter ? AppColors.primary : AppColors.primary.opacity(0.05), in: Capsule())
                                    .overlay(Capsule().stroke(AppColors.primary.opacity(selectedFilter == filter ? 0 : 0.15), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(selectedFilter == filter ? .isSelected : [])
                        }
                    }

                    if history.isEmpty {
                        ContentUnavailableView("Nenhum pagamento", systemImage: "receipt",
                                               description: Text("Não há pagamentos neste filtro."))
                    } else {
                        ForEach(history) { payment in
                            DemoPaymentRow(payment: payment)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 32)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(.white)
        .scrollIndicators(.hidden)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
    }
}

private enum PaymentHistoryFilter: String, CaseIterable, Identifiable {
    case all = "Todos"
    case paid = "Pagos"
    case scheduled = "Agendados"

    var id: String { rawValue }

    func includes(_ payment: DemoPayment) -> Bool {
        switch self {
        case .all: true
        case .paid: !payment.pending
        case .scheduled: payment.pending
        }
    }
}

private enum DemoPaymentMonth: Int, CaseIterable, Identifiable {
    case october = 10
    case november = 11
    case december = 12

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .october: "outubro"
        case .november: "novembro"
        case .december: "dezembro"
        }
    }

    var previousTitle: String {
        switch self {
        case .october: "setembro"
        case .november: "outubro"
        case .december: "novembro"
        }
    }
}

private struct PaymentMonthOverview {
    let month: DemoPaymentMonth
    let payments: [DemoPayment]
    let previousTotalCents: Int

    init(month: DemoPaymentMonth, payments: [DemoPayment]) {
        self.month = month
        self.payments = payments.filter { $0.month == month.rawValue }
        previousTotalCents = payments
            .filter { $0.month == month.rawValue - 1 && !$0.pending }
            .reduce(0) { $0 + $1.cents }
    }

    var totalCents: Int {
        payments.filter { !$0.pending }.reduce(0) { $0 + $1.cents }
    }

    var paidCount: Int { payments.filter { !$0.pending }.count }
    var scheduledCount: Int { payments.filter(\.pending).count }

    // A zero baseline has no meaningful percentage comparison.
    var change: Double? {
        guard previousTotalCents > 0 else { return nil }
        return Double(totalCents - previousTotalCents) / Double(previousTotalCents)
    }
}

private struct PaymentMonthSummary: View {
    let overview: PaymentMonthOverview
    @Binding var selectedMonth: DemoPaymentMonth

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Total pago em \(overview.month.title)")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                    Text(Money.format(Money.amount(fromCents: overview.totalCents)))
                        .font(.title2.weight(.semibold))
                        .minimumScaleFactor(0.65)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                Menu {
                    Picker("Mês de referência", selection: $selectedMonth) {
                        ForEach(DemoPaymentMonth.allCases) { month in
                            Text("\(month.title) de 2026").tag(month)
                        }
                    }
                } label: {
                    Image(systemName: "calendar")
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Selecionar mês")
                .accessibilityValue("\(selectedMonth.title) de 2026")
                .padding(.top, -12)
                .padding(.trailing, -12)
            }

            comparison
                .font(.caption)
                .foregroundStyle(.white.opacity(0.9))

            Rectangle()
                .fill(.white.opacity(0.3))
                .frame(height: 1)
                .padding(.vertical, 4)

            HStack(alignment: .top, spacing: 16) {
                statistic("Pagamentos realizados", count: overview.paidCount)
                statistic("Agendados", count: overview.scheduledCount)
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 22))
    }

    @ViewBuilder
    private var comparison: some View {
        if let change = overview.change {
            let percentage = abs(change).formatted(
                .percent.precision(.fractionLength(0)).locale(Locale(identifier: "pt_BR"))
            )
            if change < 0 {
                Label("\(percentage) menor que \(overview.month.previousTitle)", systemImage: "arrow.down.right")
            } else if change > 0 {
                Label("\(percentage) maior que \(overview.month.previousTitle)", systemImage: "arrow.up.right")
            } else {
                Label("Mesmo total de \(overview.month.previousTitle)", systemImage: "arrow.right")
            }
        } else {
            Label("Sem base de comparação em \(overview.month.previousTitle)", systemImage: "minus")
        }
    }

    private func statistic(_ title: LocalizedStringKey, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
            Text(count.formatted(.number.precision(.integerLength(2))))
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private struct NextDemoPayment: View {
    let payment: DemoPayment

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 23))
                .foregroundStyle(AppColors.primary)
                .frame(width: 44, height: 44)
                .background(AppColors.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("Próximo pagamento")
                    .font(.system(size: 14, weight: .bold))
                Text("\(payment.name) · \(payment.date.replacingOccurrences(of: " 2026", with: ""))")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Rectangle()
                .fill(AppColors.primary.opacity(0.16))
                .frame(width: 1, height: 28)
            Text(Money.format(Money.amount(fromCents: payment.cents)))
                .font(.system(size: 16, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .layoutPriority(1)
        }
        .foregroundStyle(AppColors.textPrimary)
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(AppColors.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

private struct DemoPaymentRow: View {
    let payment: DemoPayment

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: payment.icon)
                .font(.system(size: 21))
                .foregroundStyle(AppColors.primary)
                .frame(width: 44, height: 44)
                .background(AppColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top) {
                    Text(payment.name)
                        .font(.system(size: 16, weight: .semibold))
                    Spacer(minLength: 8)
                    Text(Money.format(Money.amount(fromCents: payment.cents)))
                        .font(.system(size: 15, weight: .semibold))
                        .fixedSize(horizontal: true, vertical: false)
                }
                Text(payment.detail)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                HStack {
                    Text(payment.date)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(payment.status)
                        .foregroundStyle(payment.pending ? AppColors.primary : Color.green)
                }
                .font(.system(size: 12))
            }
            .foregroundStyle(AppColors.textPrimary)
        }
        .padding(16)
        .background(Color.gray.opacity(0.035), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.primary.opacity(0.08), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

private struct DemoPayment: Identifiable {
    let id: String
    let name: String
    let detail: String
    let cents: Int
    let date: String
    let icon: String
    var pending = false
    var month = 12

    var status: String { pending ? "Agendado" : "Pago" }

    static let examples: [DemoPayment] = [
        .init(id: "energy", name: "Conta de energia", detail: "Boleto · Energia Residencial", cents: 18_990, date: "10 dez 2026", icon: "bolt"),
        .init(id: "internet", name: "Internet", detail: "Débito automático · Fibra 500 MB", cents: 11_990, date: "09 dez 2026", icon: "wifi"),
        .init(id: "water", name: "Conta de água", detail: "Pix · Serviço de abastecimento", cents: 8_450, date: "08 dez 2026", icon: "drop"),
        .init(id: "phone", name: "Telefonia", detail: "Boleto · Plano móvel", cents: 5_990, date: "07 dez 2026", icon: "iphone"),
        .init(id: "rent", name: "Aluguel", detail: "Pix agendado · Moradia", cents: 180_000, date: "15 dez 2026", icon: "house", pending: true)
    ] + previousMonthExamples(month: 11, abbreviation: "nov", amounts: [21_000, 13_000, 10_000, 7_614])
      + previousMonthExamples(month: 10, abbreviation: "out", amounts: [16_000, 11_000, 8_000, 5_000])
      + previousMonthExamples(month: 9, abbreviation: "set", amounts: [18_000, 12_000, 9_000, 6_000])

    private static func previousMonthExamples(month: Int, abbreviation: String, amounts: [Int]) -> [DemoPayment] {
        let templates: [(id: String, name: String, detail: String, icon: String)] = [
            ("energy", "Conta de energia", "Boleto · Energia Residencial", "bolt"),
            ("internet", "Internet", "Débito automático · Fibra 500 MB", "wifi"),
            ("water", "Conta de água", "Pix · Serviço de abastecimento", "drop"),
            ("phone", "Telefonia", "Boleto · Plano móvel", "iphone")
        ]
        var payments = zip(templates, amounts).enumerated().map { index, entry in
            DemoPayment(
                id: "\(month)-\(entry.0.id)", name: entry.0.name, detail: entry.0.detail,
                cents: entry.1, date: "\(10 - index) \(abbreviation) 2026",
                icon: entry.0.icon, month: month
            )
        }
        payments.append(DemoPayment(
            id: "\(month)-rent", name: "Aluguel", detail: "Pix agendado · Moradia",
            cents: 180_000, date: "15 \(abbreviation) 2026", icon: "house", pending: true, month: month
        ))
        return payments
    }
}

#Preview {
    NavigationStack {
        PaymentsView()
    }
}
