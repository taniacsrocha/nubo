import SwiftUI

struct WelcomeView: View {
    @State private var viewModel = CardGeneratorViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(spacing: 10) {
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(accentColor)

                    Text("Cartões de teste")
                        .font(.title2.weight(.semibold))

                }
                .frame(maxWidth: .infinity)
                .padding(.top, 24)

                VStack(alignment: .leading, spacing: 12) {
                    Button {
                        Task {
                            await viewModel.fetchCards()
                        }
                    } label: {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text(viewModel.isLoading ? "Gerando cartões..." : "Gerar novos cartões")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(accentColor, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(viewModel.isLoading)
                    .opacity(viewModel.isLoading ? 0.6 : 1)

                }

                if viewModel.hasLoaded && viewModel.cardsByBrand.isEmpty && !viewModel.errorsByBrand.isEmpty {
                    Text("Não foi possível carregar cartões. Confira a chave e tente novamente.")
                        .font(.subheadline)
                        .foregroundStyle(.red)
                }

                ForEach(CardBrand.defaultSearchBrands) { brand in
                    if let cards = viewModel.cardsByBrand[brand] {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(brand.displayName)
                                .font(.headline)

                            ForEach(cards) { card in
                                TestCardRow(card: card)
                            }
                        }
                    } else if let error = viewModel.errorsByBrand[brand] {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(brand.displayName)
                                .font(.headline)
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.red.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
        .navigationTitle("Wallet App")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .task {
            if !viewModel.hasLoaded {
                await viewModel.fetchCards()
            }
        }
    }

    private var accentColor: Color {
        Color(red: 0.44, green: 0.20, blue: 0.73)
    }
}

private struct TestCardRow: View {
    let card: GeneratedTestCard

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Número")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(card.number)
                    .font(.system(.body, design: .monospaced).weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            HStack(alignment: .top, spacing: 12) {
                cardDetail(title: "Bandeira", value: displayBrand)
                cardDetail(title: "Validade", value: card.expiry)
                cardDetail(title: "CVV", value: card.cvv)
            }

            if let name = card.name {
                cardDetail(title: "Titular", value: name)
            }

            if let address = card.address {
                cardDetail(title: "Endereço", value: address)
            }

            HStack(alignment: .top, spacing: 12) {
                if let city = card.city {
                    cardDetail(title: "Cidade", value: city)
                }
                if let state = card.state {
                    cardDetail(title: "Estado", value: state)
                }
                if let zipcode = card.zipcode {
                    cardDetail(title: "CEP", value: zipcode)
                }
            }

            if let country = card.country {
                cardDetail(title: "País", value: country)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private var displayBrand: String {
        CardBrand(rawValue: card.type.lowercased())?.displayName ?? card.type.capitalized
    }

    private func cardDetail(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.weight(.medium))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack {
        WelcomeView()
    }
}
