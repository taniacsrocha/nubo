import SwiftUI

/// Shared artwork for Home, card carousels, details, confirmation and reverse.
struct WalletCardBackground: View {
    let cardID: String

    var body: some View {
        let appearance = WalletCardAppearance(cardID: cardID)
        GeometryReader { geometry in
            ZStack {
                switch appearance.style {
                case 0:
                    AppColors.primary
                    Image("settings_card_artwork")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width * 0.68, height: geometry.size.height)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .clipped()
                case 1:
                    Image("limit_card_background")
                        .resizable()
                        .scaledToFill()
                case 2:
                    Image("details_card_background")
                        .resizable()
                        .scaledToFill()
                default:
                    GeneratedWalletArtwork(appearance: appearance)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
            // A subtle shade keeps white labels readable on every palette.
            .overlay(Color.black.opacity(0.10))
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

private struct GeneratedWalletArtwork: View {
    let appearance: WalletCardAppearance

    var body: some View {
        let hue = 0.70 + appearance.fraction(1) * 0.12
        ZStack {
            LinearGradient(
                colors: [
                    Color(hue: hue, saturation: 0.72, brightness: 0.66),
                    AppColors.primary,
                    Color(hue: 0.62 + appearance.fraction(2) * 0.12, saturation: 0.82, brightness: 0.32)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            Canvas { context, size in
                let drift = appearance.fraction(3)
                for index in 0..<22 {
                    let step = CGFloat(index) / 21
                    var ribbon = Path()
                    ribbon.move(to: CGPoint(x: -size.width * 0.15, y: size.height * (0.12 + step * 0.62)))
                    ribbon.addCurve(
                        to: CGPoint(x: size.width * 1.15, y: size.height * (0.20 + step * 0.72)),
                        control1: CGPoint(x: size.width * (0.25 + drift * 0.25), y: -size.height * 0.40),
                        control2: CGPoint(x: size.width * (0.36 + drift * 0.30), y: size.height * 1.40)
                    )
                    context.stroke(
                        ribbon,
                        with: .linearGradient(
                            Gradient(colors: [.cyan.opacity(0.28), .purple.opacity(0.7), .white.opacity(0.14)]),
                            startPoint: .zero, endPoint: CGPoint(x: size.width, y: size.height)
                        ),
                        lineWidth: appearance.style.isMultiple(of: 2) ? 1.2 : 3
                    )
                }
                let ringSize = size.width * (0.45 + appearance.fraction(4) * 0.40)
                let rect = CGRect(x: size.width * 0.55, y: -ringSize * 0.30, width: ringSize, height: ringSize)
                context.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.12)), lineWidth: 10)
            }
        }
    }
}

/// The opening Home card retains Nubo's original purple and line artwork.
struct HomeDefaultCardBackground: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                AppColors.primary
                Image("grafico_home")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width * 0.63,
                           height: geometry.size.width * 0.594)
                    .opacity(0.55)
                    .offset(x: geometry.size.width * 0.31, y: -4)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
