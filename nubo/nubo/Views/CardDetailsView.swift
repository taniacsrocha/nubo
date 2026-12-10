import SwiftUI

struct CardDetailsView: View {
    let card: WalletCard
    let viewModel: WalletViewModel
    var onDeleted: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @State private var showsDeleteConfirmation = false
    @State private var showsSecurityCode = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                FlippableWalletCard(card: card)
                    .id(card.id)
                    .padding(.top, 48)
                    .padding(.bottom, 46)

                cardInformation
                addressInformation
                    .padding(.top, 20)

                Button(role: .destructive) {
                    showsDeleteConfirmation = true
                } label: {
                    Text("Excluir cartão")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 196, height: 54)
                        .background(AppColors.primary, in: Capsule())
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .padding(.top, 44)
            }
            .padding(.horizontal, 36)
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
                        onDeleted()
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
        VStack(alignment: .leading, spacing: 18) {
            Button {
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

            Text("Detalhes do cartão")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
                .padding(.leading, 4)
        }
        .padding(.top, 16)
    }

    private var cardInformation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Informações do cartão")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            VStack(alignment: .leading, spacing: 4) {
                detailRow("Titular", value: card.name)
                detailRow("Bandeira", value: card.displayBrand)
                detailRow("Número", value: card.number)
                detailRow("Validade", value: card.expiry)
                securityCodeRow
            }
        }
        .padding(.horizontal, 16)
    }

    private var addressInformation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Endereço")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            VStack(alignment: .leading, spacing: 4) {
                detailRow("Logradouro", value: card.address)
                detailRow("Cidade", value: card.city)
                detailRow("Estado", value: card.state)
                detailRow("Código postal", value: card.zipcode)
                detailRow("País", value: card.country)
            }
        }
        .padding(.horizontal, 16)
    }

    private var securityCodeRow: some View {
        HStack(alignment: .center, spacing: 16) {
            Text("Código de segurança")
                .foregroundStyle(Color(white: 0.70))
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                Text(showsSecurityCode ? card.cvv : "•••")
                    .frame(width: 28, alignment: .leading)
                    .font(.system(size: 14))
                    .foregroundStyle(AppColors.textPrimary)

                Button {
                    showsSecurityCode.toggle()
                } label: {
                    Image(systemName: showsSecurityCode ? "eye.slash" : "eye")
                        .font(.system(size: 20, weight: .regular))
                        .frame(width: 44, height: 32)
                        .foregroundStyle(Color(white: 0.70))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(showsSecurityCode ? "Ocultar código de segurança" : "Mostrar código de segurança")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.system(size: 14))
        .frame(minHeight: 18)
    }

    private func detailRow(_ title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Text(title)
                .foregroundStyle(Color(white: 0.70))
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .foregroundStyle(AppColors.textPrimary)
                .font(.system(size: 14))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.system(size: 14))
        .frame(minHeight: 18)
    }
}
