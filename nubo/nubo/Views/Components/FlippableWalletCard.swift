import SwiftUI

struct FlippableWalletCard: View {
    let card: WalletCard

    var body: some View {
        WalletCardFlip(card: card, aspectRatio: 305.0 / 220.0) {
            WalletCardView(card: card, backgroundImageName: "details_card_background")
        }
    }
}

struct WalletCardFlip<Front: View>: View {
    let card: WalletCard
    let aspectRatio: CGFloat
    @ViewBuilder var front: () -> Front

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsBack = false
    @State private var isFlipping = false

    var body: some View {
        Button(action: flip) {
            ZStack {
                front()
                    .accessibilityHidden(showsBack)
                    .modifier(CardFaceRotation(angle: reduceMotion ? 0 : (showsBack ? 180 : 0)))
                    .opacity(reduceMotion && showsBack ? 0 : 1)
                WalletCardBack(card: card, aspectRatio: aspectRatio)
                    .accessibilityHidden(!showsBack)
                    .modifier(CardFaceRotation(angle: reduceMotion ? 0 : (showsBack ? 0 : -180)))
                    .opacity(reduceMotion && !showsBack ? 0 : 1)
            }
            .aspectRatio(aspectRatio, contentMode: .fit)
            .contentShape(RoundedRectangle(cornerRadius: 24))
        }
        .buttonStyle(.plain)
        .disabled(isFlipping)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(showsBack ? "Verso do cartão final \(card.lastFourDigits)" : "Frente do cartão final \(card.lastFourDigits)")
        .accessibilityValue(showsBack ? securityCodeDescription : card.displayBrand)
        .accessibilityHint(showsBack ? "Toque para mostrar a frente." : "Toque para virar e mostrar o código de segurança.")
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { showsBack = false }
            }
        }
    }

    private var securityCodeDescription: String {
        card.cvv.isEmpty ? "Código de segurança indisponível neste aparelho" : "Código de segurança: \(card.cvv)"
    }

    private func flip() {
        guard !isFlipping else { return }
        guard !reduceMotion else {
            showsBack.toggle()
            return
        }
        isFlipping = true
        withAnimation(.easeInOut(duration: 0.55), completionCriteria: .removed) {
            showsBack.toggle()
        } completion: {
            isFlipping = false
        }
    }
}

// Visibility follows the interpolated angle, hiding each face beyond 90°.
// This prevents mirrored text or both sides appearing during the rotation.
private struct CardFaceRotation: AnimatableModifier {
    var angle: Double

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    func body(content: Content) -> some View {
        content
            .opacity(abs(angle) < 90 ? 1 : 0)
            .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
    }
}

private struct WalletCardBack: View {
    let card: WalletCard
    let aspectRatio: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let scale = geometry.size.width / 305
            ZStack {
                WalletCardBackground(cardID: card.id)
                LinearGradient(colors: [.black.opacity(0.12), .black.opacity(0.55)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)

                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text(card.bank)
                            .font(.system(size: 11 * scale, weight: .semibold))
                        Spacer()
                        Text(card.displayBrand.uppercased())
                            .font(.system(size: 9 * scale, weight: .bold))
                    }
                    .padding(.horizontal, 18 * scale)
                    .padding(.vertical, 13 * scale)

                    Rectangle()
                        .fill(LinearGradient(colors: [Color(white: 0.08), Color(white: 0.18), .black],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(height: 38 * scale)

                    HStack(spacing: 0) {
                        ZStack(alignment: .leading) {
                            Color(white: 0.92)
                            VStack(spacing: 3 * scale) {
                                ForEach(0..<5) { _ in
                                    Rectangle().fill(Color.gray.opacity(0.16)).frame(height: scale)
                                }
                            }
                            .padding(.horizontal, 8 * scale)
                            Text(card.name)
                                .font(.system(size: 12 * scale, weight: .medium, design: .serif).italic())
                                .foregroundStyle(Color(white: 0.30))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .padding(.horizontal, 9 * scale)
                        }
                        Text(card.cvv.isEmpty ? "—" : card.cvv)
                            .font(.system(size: 18 * scale, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppColors.textPrimary)
                            .frame(width: 60 * scale, height: 35 * scale)
                            .background(.white)
                    }
                    .frame(height: 35 * scale)
                    .clipShape(RoundedRectangle(cornerRadius: 4 * scale))
                    .padding(.horizontal, 18 * scale)
                    .padding(.top, 14 * scale)

                    Text("CVV · Código de segurança")
                        .font(.system(size: 8 * scale, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.horizontal, 18 * scale)
                        .padding(.top, 5 * scale)

                    Spacer(minLength: 0)
                    HStack {
                        Image(systemName: "lock.shield")
                        Text("Nubo Smart Wallet")
                        Spacer()
                        Text("•••• \(card.lastFourDigits)")
                    }
                    .font(.system(size: 9 * scale, weight: .medium))
                    .padding(.horizontal, 18 * scale)
                    .padding(.bottom, 16 * scale)
                }
                .foregroundStyle(.white)
            }
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 4)
    }
}
