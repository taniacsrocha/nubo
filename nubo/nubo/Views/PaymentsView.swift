import SwiftUI

struct PaymentsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFilter: PaymentHistoryFilter = .all

    var body: some View {
        let payments = DemoPayment.examples
        let paid = payments.filter { !$0.pending }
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

                PaymentMonthSummary(totalCents: paid.reduce(0) { $0 + $1.cents }, count: paid.count)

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

private struct PaymentMonthSummary: View {
    let totalCents: Int
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Total pago em dezembro")
                        .font(.system(size: 16, weight: .semibold))
                    Text(Money.format(Money.amount(fromCents: totalCents)))
                        .font(.system(size: 36, weight: .bold))
                        .minimumScaleFactor(0.65)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                Image(systemName: "receipt")
                    .font(.system(size: 25, weight: .light))
                    .frame(width: 48, height: 48)
                    .background(.white.opacity(0.15), in: Circle())
                    .accessibilityHidden(true)
            }
            Label("\(count) pagamentos realizados", systemImage: "checkmark.circle")
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.90))
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 22))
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

    var status: String { pending ? "Agendado" : "Pago" }

    static let examples: [DemoPayment] = [
        .init(id: "energy", name: "Conta de energia", detail: "Boleto · Energia Residencial", cents: 18_990, date: "10 dez 2026", icon: "bolt"),
        .init(id: "internet", name: "Internet", detail: "Débito automático · Fibra 500 MB", cents: 11_990, date: "09 dez 2026", icon: "wifi"),
        .init(id: "water", name: "Conta de água", detail: "Pix · Serviço de abastecimento", cents: 8_450, date: "08 dez 2026", icon: "drop"),
        .init(id: "phone", name: "Telefonia", detail: "Boleto · Plano móvel", cents: 5_990, date: "07 dez 2026", icon: "iphone"),
        .init(id: "rent", name: "Aluguel", detail: "Pix agendado · Moradia", cents: 180_000, date: "15 dez 2026", icon: "house", pending: true)
    ]
}

#Preview {
    NavigationStack {
        PaymentsView()
    }
}
