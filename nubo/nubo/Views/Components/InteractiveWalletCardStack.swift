import SwiftUI

struct InteractiveWalletCardStack: View {
    let cards: [WalletCard]
    @Binding var selectedIndex: Int
    let animationNamespace: Namespace.ID
    var usesLimitArtwork = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dragOffset: CGFloat = 0

    private let stackSpacing: CGFloat = 20
    private let scaleReduction: CGFloat = 0.08

    private var springAnimation: Animation? {
        reduceMotion ? nil : .spring(
            response: 0.48,
            dampingFraction: 0.78,
            blendDuration: 0.12
        )
    }

    private var currentIndex: Int {
        min(max(selectedIndex, 0), max(cards.count - 1, 0))
    }

    private var visibleDepth: Int {
        min(max(cards.count - 1, 0), 2)
    }

    var body: some View {
        VStack(spacing: 8) {
            if !cards.isEmpty {
                ZStack(alignment: .top) {
                    ForEach(Array(cards.enumerated()), id: \.element.id) { item in
                        let depth = (item.offset - currentIndex + cards.count) % cards.count
                        let layer = min(depth, visibleDepth)
                        let isSelected = depth == 0

                        WalletCardView(
                            card: item.element,
                            usesSettingsArtwork: !usesLimitArtwork,
                            usesLimitArtwork: usesLimitArtwork
                        )
                            .matchedGeometryEffect(id: "stack-\(item.element.id)", in: animationNamespace)
                            .matchedTransitionSource(id: item.element.id, in: animationNamespace)
                            .scaleEffect(1 - CGFloat(layer) * scaleReduction, anchor: .top)
                            .offset(
                                x: isSelected ? dragOffset : 0,
                                y: CGFloat(visibleDepth - layer) * stackSpacing
                            )
                            .rotationEffect(
                                .degrees(isSelected && !reduceMotion ? Double(dragOffset / 40) : 0)
                            )
                            .opacity(depth <= visibleDepth ? 1 - Double(layer) * 0.08 : 0)
                            .zIndex(Double(cards.count - depth))
                            .shadow(
                                color: .black.opacity(isSelected ? 0.18 : 0.08),
                                radius: isSelected ? 12 : 5,
                                y: 5
                            )
                            .allowsHitTesting(isSelected)
                            .accessibilityHidden(!isSelected)
                    }
                }
                .padding(.bottom, CGFloat(visibleDepth) * stackSpacing)
                .contentShape(Rectangle())
                .simultaneousGesture(cardDragGesture)
                .onTapGesture { changeCard(direction: 1) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(
                    "\(WalletCardAppearance(cardID: cards[currentIndex].id).productName), \(cards[currentIndex].displayBrand), final \(cards[currentIndex].lastFourDigits)"
                )
                .accessibilityValue("Cartão \(currentIndex + 1) de \(cards.count)")
                .accessibilityHint("Deslize para cima ou para baixo para selecionar outro cartão.")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: changeCard(direction: 1)
                    case .decrement: changeCard(direction: -1)
                    @unknown default: break
                    }
                }

                if cards.count > 1 {
                    pageIndicators
                }
            }
        }
        .padding(.horizontal, 14)
        .sensoryFeedback(.selection, trigger: selectedIndex)
        .onChange(of: cards.map(\.id)) { _, _ in
            // A deletion or a physical/virtual filter change cancels the current drag.
            dragOffset = 0
        }
    }

    private var pageIndicators: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(Array(cards.enumerated()), id: \.element.id) { item in
                    Button {
                        selectCard(at: item.offset)
                    } label: {
                        Capsule()
                            .fill(
                                currentIndex == item.offset
                                    ? AppColors.primary
                                    : AppColors.primary.opacity(0.2)
                            )
                            .frame(width: currentIndex == item.offset ? 24 : 7, height: 7)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Selecionar cartão \(item.offset + 1), final \(item.element.lastFourDigits)")
                    .accessibilityAddTraits(currentIndex == item.offset ? .isSelected : [])
                }
            }
            .frame(minWidth: 44 * CGFloat(cards.count))
        }
        .scrollIndicators(.hidden)
        .defaultScrollAnchor(.center)
        .frame(height: 44)
    }

    private var cardDragGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard cards.count > 1,
                      abs(value.translation.width) > abs(value.translation.height) else { return }
                dragOffset = reduceMotion ? 0 : max(-100, min(100, value.translation.width * 0.65))
            }
            .onEnded { value in
                let horizontal = value.translation.width
                guard abs(horizontal) > abs(value.translation.height) else {
                    resetDrag()
                    return
                }
                if horizontal < -65 || value.predictedEndTranslation.width < -140 {
                    changeCard(direction: 1)
                } else if horizontal > 65 || value.predictedEndTranslation.width > 140 {
                    changeCard(direction: -1)
                } else {
                    resetDrag()
                }
            }
    }

    private func resetDrag() {
        withAnimation(springAnimation) {
            dragOffset = 0
        }
    }

    private func changeCard(direction: Int) {
        guard cards.count > 1 else {
            resetDrag()
            return
        }
        selectCard(at: (currentIndex + direction + cards.count) % cards.count)
    }

    private func selectCard(at index: Int) {
        guard cards.indices.contains(index) else { return }
        withAnimation(springAnimation) {
            selectedIndex = index
            dragOffset = 0
        }
    }
}

#Preview("Pilha interativa") {
    InteractiveWalletCardStackPreview()
}

private struct InteractiveWalletCardStackPreview: View {
    @State private var selectedIndex = 0
    @Namespace private var animationNamespace

    private let cards = (0..<3).map { index in
        WalletCard(
            id: "stack-preview-\(index)",
            number: "•••• •••• •••• \(3595 + index)",
            type: index == 1 ? "mastercard" : "visa",
            expiry: "08/29", cvv: "", name: "ITALO ROCHA", bank: "Nubo Bank",
            status: "Ativo", creditLimitCents: 1_800_000, isVirtual: false,
            address: "", city: "", state: "", zipcode: "", country: "Brasil"
        )
    }

    var body: some View {
        VStack {
            InteractiveWalletCardStack(
                cards: cards,
                selectedIndex: $selectedIndex,
                animationNamespace: animationNamespace
            )
            Text("Cartão selecionado: \(selectedIndex + 1)")
                .font(.headline)
        }
        .padding(24)
    }
}
