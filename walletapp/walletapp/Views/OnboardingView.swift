
import SwiftUI

struct OnboardingView: View {

    let onStart: () -> Void

    var body: some View {

        GeometryReader { geometry in

            let width = geometry.size.width
            let height = geometry.size.height

            let scale = min(
                width / 285,
                height / 616
            )

            ZStack {

                // FUNDO ANIMADO

                AnimatedBackground()

                // SIMBOLO FIXO DA NUBO

                Image("nubo_onboarding_symbol")
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: 125 * scale,
                        height: 107 * scale
                    )
                    .position(
                        x: width / 2,
                        y: height * 0.25
                    )
                    .accessibilityHidden(true)

                // IDENTIDADE VISUAL

                VStack(spacing: 0) {

                    Text("Nubo")
                        .font(
                            .system(
                                size: 36 * scale,
                                weight: .bold
                            )
                        )
                        .tracking(0.5 * scale)

                    Text("Smart Wallet")
                        .font(
                            .system(
                                size: 12 * scale,
                                weight: .bold
                            )
                        )
                }
                .foregroundStyle(.white)
                .position(
                    x: width / 2,
                    y: height * 0.373
                )
                .accessibilityElement(children: .combine)

                // TEXTO DE APRESENTACAO

                Text(
                    "Seus Cartões, gastos\ne limites, tudo em um\nsó lugar."
                )
                .font(
                    .system(
                        size: 18 * scale,
                        weight: .semibold
                    )
                )
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )
                .frame(width: 235 * scale)
                .position(
                    x: width / 2,
                    y: height * 0.547
                )

                // BOTAO COMECAR

                Button(action: onStart) {

                    HStack(spacing: 10 * scale) {

                        Text("Começar")
                            .font(
                                .system(
                                    size: 14 * scale,
                                    weight: .semibold
                                )
                            )

                        Image(systemName: "arrow.right")
                            .font(
                                .system(
                                    size: 18 * scale,
                                    weight: .medium
                                )
                            )
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.primary)
                    .frame(
                        width: 166 * scale,
                        height: max(44, 50 * scale)
                    )
                    .background(.white, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .position(
                    x: width / 2,
                    y: height * 0.818
                )
            }
            .frame(
                width: width,
                height: height
            )
            .clipped()
        }
        .ignoresSafeArea()
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden()
    }
}

#Preview {

    OnboardingView(onStart: {})
}
