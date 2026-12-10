import SwiftUI

struct PaymentsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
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

                Text("Pagamentos recentes")
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)

                ForEach(DemoPayment.examples) { payment in
                    DemoPaymentRow(payment: payment)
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
