import SwiftUI

struct CardDetailsView: View {
    let card: WalletCard
    let viewModel: WalletViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var showsDeleteConfirmation = false
    @State private var showsSecurityCode = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                WalletCardView(card: card)

                cardInformation
                addressInformation

                Button(role: .destructive) {
                    showsDeleteConfirmation = true
                } label: {
                    Text("Excluir cartão")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(AppColors.primary, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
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
        ZStack {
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
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("Detalhes do cartão")
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.leading, 6)
        }
        .padding(.top, 12)
    }

    private var cardInformation: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Informações do cartão")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)

            VStack(alignment: .leading, spacing: 12) {
                detailRow("Titular", value: card.name)
                detailRow("Bandeira", value: card.displayBrand)
                detailRow("Numero", value: card.number)
                detailRow("Validade", value: card.expiry)
                detailRow("Limite", value: Money.format(Money.amount(fromCents: card.creditLimitCents)))
                securityCodeRow
            }
        }
        .padding(.top, 2)
    }

    private var addressInformation: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Endereço")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)

            VStack(alignment: .leading, spacing: 12) {
                detailRow("Logradouro", value: card.address)
                detailRow("Cidade", value: card.city)
                detailRow("Estado", value: card.state)
                detailRow("Codigo postal", value: card.zipcode)
                detailRow("Pais", value: card.country)
            }
        }
    }

    private var securityCodeRow: some View {
        HStack(alignment: .center, spacing: 16) {
            Text("Código de segurança")
                .foregroundStyle(.secondary)
                .frame(width: 170, alignment: .leading)

            Text(showsSecurityCode ? card.cvv : "•••")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(AppColors.textPrimary)

            Spacer()

            Button {
                showsSecurityCode.toggle()
            } label: {
                Image(systemName: showsSecurityCode ? "eye.slash" : "eye")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(showsSecurityCode ? "Ocultar código de segurança" : "Mostrar código de segurança")
        }
        .font(.system(size: 16))
        .frame(minHeight: 22)
    }

    private func detailRow(_ title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 170, alignment: .leading)
            Text(value)
                .foregroundStyle(AppColors.textPrimary)
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.system(size: 16))
        .frame(minHeight: 22)
    }
}
