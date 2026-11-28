import SwiftUI

struct OnboardingView: View {
    let onStart: () -> Void

    var body: some View {
        GeometryReader { geometry in
            // Reference artwork: 285 × 616. Keep the composition proportional.
            let scale = min(geometry.size.width / 285, geometry.size.height / 616)

            ZStack {
                OnboardingBackground()
                    .accessibilityHidden(true)

                VStack(spacing: 0) {
                    Text("Nubo")
                        .font(.system(size: 36 * scale, weight: .bold))
                        .tracking(0.5 * scale)

                    Text("Smart Wallet")
                        .font(.system(size: 12 * scale, weight: .bold))
                }
                .foregroundStyle(.white)
                .position(x: geometry.size.width / 2, y: geometry.size.height * 0.373)
                .accessibilityElement(children: .combine)

                Text("Seus Cartões, gastos\ne limites, tudo em um\nsó lugar.")
                    .font(.system(size: 18 * scale, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: 235 * scale)
                    .position(x: geometry.size.width / 2, y: geometry.size.height * 0.547)

                Button(action: onStart) {
                    HStack(spacing: 10 * scale) {
                        Text("Começar")
                            .font(.system(size: 14 * scale, weight: .semibold))

                        Image(systemName: "arrow.right")
                            .font(.system(size: 18 * scale, weight: .medium))
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 166 * scale, height: max(44, 50 * scale))
                    .background(.white, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .position(x: geometry.size.width / 2, y: geometry.size.height * 0.818)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .toolbar(.hidden, for: .navigationBar)
        .statusBarHidden()
    }
}

private struct OnboardingBackground: View {
    var body: some View {
        GeometryReader { geometry in
            // The symbol is baked into the image. Move the upper artwork up,
            // then extend only the lower artwork to preserve the symbol's shape.
            let width = max(geometry.size.width, geometry.size.height * 941 / 1672)
            let height = geometry.size.height

            VStack(spacing: 0) {
                Image("onboarding_background")
                    .resizable()
                    .frame(width: width, height: height)
                    .offset(y: -height * 0.06)
                    .frame(width: geometry.size.width, height: height * 0.6, alignment: .top)
                    .clipped()

                Image("onboarding_background")
                    .resizable()
                    .frame(width: width, height: height * (20 / 17))
                    .frame(width: geometry.size.width, height: height * 0.4, alignment: .bottom)
                    .clipped()
            }
        }
    }
}

#Preview {
    OnboardingView(onStart: {})
}
