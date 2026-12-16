import SwiftUI

struct WalletCardView: View {
    let card: WalletCard
    let displayNumber: String
    let usesSettingsArtwork: Bool
    let usesLimitArtwork: Bool

    static let aspectRatio: CGFloat = 305.0 / 220.0

    init(
        card: WalletCard,
        displayNumber: String? = nil,
        usesSettingsArtwork: Bool = false,
        usesLimitArtwork: Bool = false
    ) {
        self.card = card
        self.displayNumber = displayNumber ?? card.number
        self.usesSettingsArtwork = usesSettingsArtwork
        self.usesLimitArtwork = usesLimitArtwork
    }

    var body: some View {
        WalletCardFace(
            card: card,
            displayNumber: displayNumber,
            usesSettingsArtwork: usesSettingsArtwork,
            usesLimitArtwork: usesLimitArtwork
        )
            .aspectRatio(Self.aspectRatio, contentMode: .fit)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(card.displayBrand), cartão final \(card.lastFourDigits), validade \(card.expiry)")
    }
}

private struct WalletCardFace: View {
    let card: WalletCard
    let displayNumber: String
    let usesSettingsArtwork: Bool
    let usesLimitArtwork: Bool

    var body: some View {
        GeometryReader { geometry in
            let scale = geometry.size.width / 305

            ZStack(alignment: .topLeading) {
                if usesLimitArtwork {
                    Image("limit_card_background")
                        .resizable()
                        .scaledToFill()
                } else if usesSettingsArtwork {
                    Image("settings_card_artwork")
                        .resizable()
                        .scaledToFill()
                } else {
                    WalletCardBackground(cardID: card.id)
                }

                Image("settings_card_footer")
                    .resizable()
                    .saturation(0)
                    .frame(height: 56 * scale)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .accessibilityHidden(true)

                Text(card.bank)
                    .font(.system(size: 14 * scale, weight: .bold))
                    .offset(x: 12 * scale, y: 18 * scale)

                Image("settings_chip")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 41 * scale, height: 36 * scale)
                    .offset(x: 16 * scale, y: 67 * scale)
                    .accessibilityHidden(true)

                Image("contactless")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24 * scale, height: 24 * scale)
                    .offset(x: 257 * scale, y: 57 * scale)
                    .accessibilityHidden(true)

                Text(displayNumber)
                    .font(.system(size: 18 * scale, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(width: 279 * scale, alignment: .leading)
                    .offset(x: 12 * scale, y: 121 * scale)

                HStack(alignment: .bottom, spacing: 10 * scale) {
                    VStack(alignment: .leading, spacing: 12 * scale) {
                        Text("Nome Titular")
                            .font(.system(size: 9 * scale))
                        Text(card.name)
                            .font(.system(size: 11 * scale, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 12 * scale) {
                        Text("Data expiração")
                            .font(.system(size: 9 * scale))
                        Text(card.expiry)
                            .font(.system(size: 11 * scale, weight: .semibold))
                    }

                    Spacer(minLength: 4 * scale)

                    if card.displayBrand.lowercased() == "visa" {
                        Image("settings_visa")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 49 * scale, height: 48 * scale)
                            .accessibilityHidden(true)
                    } else if card.displayBrand.lowercased() == "mastercard" {
                        Image("mastercard_logo")
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 49 * scale, height: 48 * scale)
                            .accessibilityHidden(true)
                    } else {
                        Text(card.displayBrand.uppercased())
                            .font(.system(size: 14 * scale, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                .padding(.horizontal, 14 * scale)
                .padding(.bottom, 10 * scale)
                .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .foregroundStyle(.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(card.bank), \(card.name), \(card.displayBrand), cartão final \(card.lastFourDigits), validade \(card.expiry)")
    }
}
