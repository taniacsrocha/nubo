import SwiftUI

struct CardDetailsView: View {
    let card: WalletCard
    let viewModel: WalletViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var showsDeleteConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                WalletCardView(card: card)

                VStack(spacing: 0) {
                    detailRow("Nome", value: card.name)
                    detailRow("Banco", value: card.bank)
                    detailRow("Conta", value: "•••• •••• •••• \(card.lastFourDigits)")
                    detailRow("Status", value: card.status)
                    detailRow("Validade", value: card.expiry, isLast: true)
                }
                .padding(.horizontal, 16)
                .background(.white, in: RoundedRectangle(cornerRadius: 18))

                Button(role: .destructive) {
                    showsDeleteConfirmation = true
                } label: {
                    Text("Excluir Cartão")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(AppColors.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .padding(.top, 10)
            }
            .padding(20)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog(
            "Excluir este cartão?",
            isPresented: $showsDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Excluir cartão", role: .destructive) {
                Task {
                    if await viewModel.deleteCard(id: card.id) {
                        dismiss()
                    }
                }
            }
            Button("Cancelar", role: .cancel) { }
        } message: {
            Text("Esta ação removerá o cartão da sua carteira.")
        }
    }

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .overlay(Circle().stroke(AppColors.primary, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Voltar")

            Spacer()

            Text("Detalhes do cartão")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)

            Spacer()
            Color.clear.frame(width: 42, height: 42)
        }
        .padding(.top, 8)
    }

    private func detailRow(_ title: String, value: String, isLast: Bool = false) -> some View {
        HStack(spacing: 16) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(value)
                .fontWeight(.medium)
                .foregroundStyle(AppColors.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(.vertical, 15)
        .overlay(alignment: .bottom) {
            if !isLast {
                Divider()
            }
        }
    }
}
