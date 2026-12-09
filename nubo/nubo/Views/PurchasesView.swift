import SwiftUI

struct PurchasesView: View {
    @Environment(\.dismiss) private var dismiss
    let transactions: [WalletTransaction]
    let cardLabel: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .frame(width: 32, height: 32)
                        .overlay(Circle().stroke(AppColors.primary, lineWidth: 2))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppColors.primary)
                .accessibilityLabel("Voltar")

                Text(cardLabel.map { "Transações de \($0)" } ?? "Transações do cartão")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppColors.textPrimary)
                    .padding(.leading, 10)
                    .accessibilityAddTraits(.isHeader)

                if transactions.isEmpty {
                    ContentUnavailableView(
                        "Nenhuma transação",
                        systemImage: "creditcard",
                        description: Text("As transações deste cartão aparecerão aqui.")
                    )
                    .frame(minHeight: 230)
                } else {
                    VStack(spacing: 18) {
                        ForEach(transactions) { transaction in
                            PurchaseRow(transaction: transaction)
                        }
                    }
                    .padding(.horizontal, 5)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 24)
            .padding(.bottom, 40)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .scrollIndicators(.hidden)
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
    }
}

private struct PurchaseRow: View {
    let transaction: WalletTransaction

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            logo
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(transaction.merchant)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("\(transaction.direction == .expense ? "– " : "+ ")\(Money.format(transaction.amount))")
                        .fixedSize(horizontal: true, vertical: false)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(red: 0.035, green: 0.065, blue: 0.14))

                Text("\(transaction.category) · \(transaction.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(Color(red: 0.58, green: 0.58, blue: 0.64))
            }
            .padding(.top, 1)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }

    private var logo: some View {
        Group {
            if let image = transaction.iconName {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
            } else {
                Image(systemName: "creditcard.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 44, height: 44)
            }
        }
    }
}

#Preview {
    NavigationStack {
        PurchasesView(transactions: [], cardLabel: nil)
    }
}
