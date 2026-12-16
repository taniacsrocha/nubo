import SwiftUI

struct WalletCardCarousel<CardContent: View>: View {

    let cardCount: Int

    @Binding var selectedIndex: Int

    @ViewBuilder let cardContent: (Int) -> CardContent
    let showsPagination: Bool

    init(
        cardCount: Int,
        selectedIndex: Binding<Int>,
        showsPagination: Bool = true,
        @ViewBuilder cardContent: @escaping (Int) -> CardContent
    ) {
        self.cardCount = cardCount
        self._selectedIndex = selectedIndex
        self.showsPagination = showsPagination
        self.cardContent = cardContent
    }

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @State private var dragOffset: CGFloat = 0
    @State private var isAnimating = false
    @State private var isDragging = false

    // MARK: - Configuration

    private let animationDuration: Double = 0.45
    private let swipeThreshold: CGFloat = 60
    private let cardSpacing: CGFloat = 16

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            if cardCount > 0,
               (0..<cardCount).contains(selectedIndex) {

                cardContent(selectedIndex)
                    .hidden()
                    .accessibilityHidden(true)
                    .overlay {

                        GeometryReader { geometry in

                            let width = geometry.size.width
                            let distance = width + cardSpacing

                            ZStack {

                                // Cartao anterior

                                if cardCount > 1 {

                                    cardContent(previousIndex)
                                        .frame(width: width)
                                        .offset(
                                            x: -distance + dragOffset
                                        )
                                        .allowsHitTesting(false)
                                        .accessibilityHidden(true)
                                }

                                // Cartao atual

                                cardContent(selectedIndex)
                                    .frame(width: width)
                                    .contentShape(Rectangle())
                                    .offset(x: dragOffset)
                                    .allowsHitTesting(!isAnimating)
                                    .simultaneousGesture(
                                        dragGesture(distance: distance)
                                    )

                                // Proximo cartao

                                if cardCount > 1 {

                                    cardContent(nextIndex)
                                        .frame(width: width)
                                        .offset(
                                            x: distance + dragOffset
                                        )
                                        .allowsHitTesting(false)
                                        .accessibilityHidden(true)
                                }
                            }
                            .frame(
                                width: width,
                                height: geometry.size.height
                            )
                            .clipped()
                        }
                    }
                    .accessibilityAction(
                        named: Text("Próximo cartão")
                    ) {
                        moveCard(direction: 1)
                    }
                    .accessibilityAction(
                        named: Text("Cartão anterior")
                    ) {
                        moveCard(direction: -1)
                    }
            }

            // Indicador de paginacao

            if showsPagination && cardCount > 1 {

                paginationIndicator
            }
        }
        .sensoryFeedback(
            .selection,
            trigger: selectedIndex
        )
        .onChange(of: cardCount) { _, count in

            guard count > 0 else {

                selectedIndex = 0
                dragOffset = 0
                return
            }

            selectedIndex = min(
                max(selectedIndex, 0),
                count - 1
            )
        }
    }

    // MARK: - Navigation

    private var nextIndex: Int {

        guard cardCount > 0 else { return 0 }

        return (selectedIndex + 1) % cardCount
    }

    private var previousIndex: Int {

        guard cardCount > 0 else { return 0 }

        return (selectedIndex - 1 + cardCount) % cardCount
    }

    // MARK: - Drag Gesture

    private func dragGesture(
        distance: CGFloat
    ) -> some Gesture {

        DragGesture(minimumDistance: 15)

            .onChanged { value in

                guard cardCount > 1,
                      !isAnimating,
                      !reduceMotion
                else { return }

                let horizontal = value.translation.width
                let vertical = value.translation.height

                guard isDragging ||
                      abs(horizontal) > abs(vertical)
                else { return }

                isDragging = true

                dragOffset = max(
                    -distance,
                    min(distance, horizontal)
                )
            }

            .onEnded { value in

                guard cardCount > 1,
                      !isAnimating
                else { return }

                let horizontal = value.translation.width
                let vertical = value.translation.height

                defer {
                    isDragging = false
                }

                guard abs(horizontal) > abs(vertical) else {

                    resetPosition()
                    return
                }

                let predicted =
                    value.predictedEndTranslation.width

                if horizontal < -swipeThreshold ||
                   predicted < -distance * 0.35 {

                    animateSlide(
                        direction: 1,
                        distance: distance
                    )

                } else if horizontal > swipeThreshold ||
                          predicted > distance * 0.35 {

                    animateSlide(
                        direction: -1,
                        distance: distance
                    )

                } else {

                    resetPosition()
                }
            }
    }

    // MARK: - Slide Animation

    private func animateSlide(
        direction: Int,
        distance: CGFloat
    ) {

        guard cardCount > 1,
              !isAnimating
        else { return }

        if reduceMotion {

            updateIndex(direction: direction)
            dragOffset = 0
            return
        }

        isAnimating = true

        withAnimation(
            .easeInOut(duration: animationDuration),
            completionCriteria: .removed
        ) {

            dragOffset = direction == 1
                ? -distance
                : distance

        } completion: {

            var transaction = Transaction()
            transaction.disablesAnimations = true

            withTransaction(transaction) {

                updateIndex(direction: direction)

                dragOffset = 0
                isAnimating = false
            }
        }
    }

    // MARK: - Reset Position

    private func resetPosition() {

        withAnimation(
            reduceMotion
                ? nil
                : .easeOut(duration: 0.25)
        ) {

            dragOffset = 0
        }
    }

    private func updateIndex(direction: Int) {

        guard cardCount > 0 else {

            selectedIndex = 0
            return
        }

        selectedIndex =
            (selectedIndex + direction + cardCount)
            % cardCount
    }

    private func moveCard(direction: Int) {

        guard cardCount > 1,
              !isAnimating,
              !isDragging
        else { return }

        withAnimation(
            reduceMotion
                ? nil
                : .easeInOut(duration: animationDuration)
        ) {

            updateIndex(direction: direction)
        }
    }

    // MARK: - Pagination

    private var paginationIndicator: some View {

        HStack(spacing: 6) {

            ForEach(0..<cardCount, id: \.self) { index in

                Capsule()
                    .fill(
                        index == selectedIndex
                            ? AppColors.primary
                            : AppColors.primary.opacity(0.20)
                    )
                    .frame(
                        width: index == selectedIndex ? 18 : 6,
                        height: 6
                    )
            }
        }
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.25),
            value: selectedIndex
        )
        .accessibilityLabel(
            "Cartão \(selectedIndex + 1) de \(cardCount)"
        )
    }
}
