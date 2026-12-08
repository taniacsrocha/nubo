import SwiftUI

struct PurchasesView: View {
    @Environment(\.dismiss) private var dismiss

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

                Text("Suas compras")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppColors.textPrimary)
                    .padding(.leading, 10)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: 18) {
                    ForEach(Purchase.samples) { purchase in
                        PurchaseRow(purchase: purchase)
                    }
                }
                .padding(.horizontal, 5)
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

private struct Purchase: Identifiable {
    let id: String
    let merchant: String
    let category: String
    let amount: String
    let image: String?
    let initials: String
    let color: Color

    // Display data from the supplied design, until purchase history is available.
    static let samples: [Purchase] = [
        Purchase(id: "netflix", merchant: "Netflix", category: "Entertainment", amount: "– R$90", image: "purchase_netflix", initials: "N", color: .black),
        Purchase(id: "amazon", merchant: "Amazon", category: "Ecommerce", amount: "– R$100", image: "purchase_amazon", initials: "a", color: .black),
        Purchase(id: "steam", merchant: "Steam", category: "Games", amount: "– R$500", image: "home_steam", initials: "S", color: Color(red: 0.10, green: 0.25, blue: 0.35)),
        Purchase(id: "apple-pay", merchant: "Apple pay", category: "Entertainment", amount: "– R$100", image: "purchase_apple_pay", initials: "", color: .black),
        Purchase(id: "new-balance", merchant: "New balance", category: "Ecommerce", amount: "– R$2200", image: "purchase_new_balance", initials: "", color: .black),
        Purchase(id: "walmart", merchant: "Walmart", category: "Supermercado", amount: "– R$340", image: nil, initials: "W", color: .blue),
        Purchase(id: "centauro", merchant: "Centauro", category: "Ecommerce", amount: "– R$1540", image: "purchase_centauro", initials: "C", color: .red),
        Purchase(id: "mobly", merchant: "Mobly", category: "Ecommerce", amount: "– R$4100", image: "purchase_mobly", initials: "", color: .clear),
        Purchase(id: "latam", merchant: "Latam airlines", category: "Passagens aereas", amount: "– R$5440", image: "purchase_latam", initials: "", color: .clear),
        Purchase(id: "adidas", merchant: "Adidas", category: "Ecommerce", amount: "– R$1230", image: "home_adidas", initials: "A", color: .black),
        Purchase(id: "playstation", merchant: "Playstation", category: "Games", amount: "– R$1300", image: "purchase_playstation", initials: "", color: .clear)
    ]
}

private struct PurchaseRow: View {
    let purchase: Purchase

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            logo
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(purchase.merchant)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(purchase.amount)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(red: 0.035, green: 0.065, blue: 0.14))

                Text(purchase.category)
                    .font(.subheadline)
                    .foregroundStyle(Color(red: 0.58, green: 0.58, blue: 0.64))
            }
            .padding(.top, 1)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }

    private var circularLogo: Bool {
        ["netflix", "steam", "adidas", "centauro"].contains(purchase.id)
    }

    private var logo: some View {
        ZStack {
            if let image = purchase.image {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .background(purchase.id == "netflix" ? Color.black : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: circularLogo ? 22 : 0))
            } else {
                Circle().fill(purchase.color)
                Text(purchase.initials)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
            }
        }
    }
}

#Preview {
    NavigationStack {
        PurchasesView()
    }
}
