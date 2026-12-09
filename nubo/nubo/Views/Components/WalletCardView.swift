import SwiftUI

struct WalletCardView: View {
    let card: WalletCard
    let usesSettingsArtwork: Bool
    let usesLimitArtwork: Bool

    init(card: WalletCard, usesSettingsArtwork: Bool = false, usesLimitArtwork: Bool = false) {
        self.card = card
        self.usesSettingsArtwork = usesSettingsArtwork
        self.usesLimitArtwork = usesLimitArtwork
    }

    var body: some View {
        if usesSettingsArtwork || usesLimitArtwork {
            SettingsWalletCardArtwork(card: card, usesLimitArtwork: usesLimitArtwork)
        } else {
            standardCard
        }
    }

    private var standardCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.55, green: 0.17, blue: 0.96),
                            Color(red: 0.48, green: 0.16, blue: 0.91)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            CardArtworkPattern()
                .stroke(.white.opacity(0.28), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .padding(.horizontal, -12)
                .padding(.top, -24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(card.bank)
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                }

                HStack {
                    CardChip()
                        .frame(width: 38, height: 29)
                    Spacer()
                    Image("contactless")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                }
                .padding(.top, 22)

                Spacer(minLength: 18)

                Text(card.number)
                    .font(.system(.title3, design: .monospaced).weight(.medium))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                HStack(alignment: .bottom, spacing: 10) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Nome Titular")
                            .font(.system(size: 9))
                        Text(card.name)
                            .font(.system(size: 11, weight: .semibold))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("Data expiração")
                            .font(.system(size: 9))
                        Text(card.expiry)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if card.displayBrand.lowercased() == "visa" {
                        Image("visa_logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 55, height: 23)
                    } else {
                        Text(card.displayBrand.uppercased())
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                    }
                }
                .padding(.top, 19)
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(.white.opacity(0.22))
                .overlay(alignment: .top) {
                    Rectangle().fill(.white.opacity(0.22)).frame(height: 1)
                }
                .padding(.horizontal, -18)
                .padding(.bottom, -18)
            }
            .foregroundStyle(.white)
            .padding(18)
        }
        .aspectRatio(1.42, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: AppColors.primary.opacity(0.2), radius: 12, x: 0, y: 7)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(card.displayBrand), cartão final \(card.lastFourDigits), validade \(card.expiry)")
    }
}

private struct CardChip: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(red: 1, green: 0.82, blue: 0.46))
            .overlay {
                GeometryReader { geometry in
                    Path { path in
                        let width = geometry.size.width
                        let height = geometry.size.height
                        path.move(to: CGPoint(x: 0, y: height / 2))
                        path.addLine(to: CGPoint(x: width, y: height / 2))
                        path.move(to: CGPoint(x: width / 2, y: 0))
                        path.addLine(to: CGPoint(x: width / 2, y: height))
                        path.move(to: CGPoint(x: width * 0.28, y: 0))
                        path.addLine(to: CGPoint(x: width * 0.28, y: height))
                        path.move(to: CGPoint(x: width * 0.72, y: 0))
                        path.addLine(to: CGPoint(x: width * 0.72, y: height))
                    }
                    .stroke(AppColors.primary.opacity(0.8), lineWidth: 1.2)
                }
                .padding(5)
            }
            .accessibilityHidden(true)
    }
}

private struct CardArtworkPattern: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -rect.width * 0.1, y: rect.height * 0.13))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.56, y: rect.height * 0.58),
            control1: CGPoint(x: rect.width * 0.1, y: -rect.height * 0.15),
            control2: CGPoint(x: rect.width * 0.3, y: rect.height * 0.85)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 0.68, y: rect.height * 0.24),
            control1: CGPoint(x: rect.width * 0.84, y: rect.height * 0.32),
            control2: CGPoint(x: rect.width * 0.4, y: rect.height * 0.08)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 1.1, y: rect.height * 0.78),
            control1: CGPoint(x: rect.width * 0.56, y: rect.height * 0.52),
            control2: CGPoint(x: rect.width * 0.78, y: rect.height * 0.9)
        )
        return path
    }
}

private struct SettingsWalletCardArtwork: View {
    let card: WalletCard
    let usesLimitArtwork: Bool

    var body: some View {
        GeometryReader { geometry in
            let scale = geometry.size.width / 305

            ZStack(alignment: .topLeading) {
                if usesLimitArtwork {
                    Image("limit_card_background")
                        .resizable()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .accessibilityHidden(true)
                } else {
                    Color(red: 0.59, green: 0.20, blue: 1)
                }

                Image("settings_card_artwork")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 198 * scale, height: geometry.size.height, alignment: .topTrailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .opacity(usesLimitArtwork ? 0 : 1)
                    .accessibilityHidden(true)

                // The artwork continues behind the translucent footer asset.
                Image("settings_card_footer")
                    .resizable()
                    .saturation(usesLimitArtwork ? 0 : 1)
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

                Text(card.number)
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
        .aspectRatio(305.0 / 220.0, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(card.bank), \(card.name), \(card.displayBrand), cartão final \(card.lastFourDigits), validade \(card.expiry)")
    }
}
