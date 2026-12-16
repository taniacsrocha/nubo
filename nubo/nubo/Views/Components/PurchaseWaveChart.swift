import SwiftUI

struct PurchaseWaveChart: View {
    let months: [CardPurchaseMonth]
    let levels: [CGFloat]
    let selectedMonth: Date
    let totalCents: Int
    let onSelect: (Date) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let purple = Color(red: 0.59, green: 0.20, blue: 1)

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                let markerIndex = months.firstIndex { $0.date == selectedMonth } ?? 2
                let markerX = geometry.size.width * CGFloat(markerIndex) / 4
                let markerY = geometry.size.height * (1 - levels[markerIndex] * 0.8) - 6
                ZStack(alignment: .topLeading) {
                    PurchaseWave(levels: levels, filled: true)
                        .fill(LinearGradient(colors: [purple.opacity(0.35), purple.opacity(0.015)],
                                             startPoint: .top, endPoint: .bottom))
                    PurchaseWave(levels: levels, filled: false)
                        .stroke(purple, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    Circle()
                        .fill(purple)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(.white, lineWidth: 1.5))
                        .position(x: markerX, y: markerY)
                    VStack(spacing: -2) {
                        Text(Money.format(Money.amount(fromCents: totalCents)))
                            .font(.system(size: 14))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 5)
                            .background(purple, in: RoundedRectangle(cornerRadius: 8))
                        Image(systemName: "triangle.fill")
                            .font(.system(size: 9))
                            .rotationEffect(.degrees(180))
                            .foregroundStyle(purple)
                    }
                    .fixedSize()
                    .position(x: min(max(markerX, 60), geometry.size.width - 60), y: max(markerY - 30, 15))
                }
            }
            .frame(height: 136)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Compras do mês selecionado")
            .accessibilityValue(Money.format(Money.amount(fromCents: totalCents)))
            .accessibilityHint("A curva representa a distribuição das compras ao longo do mês.")

            HStack(spacing: 0) {
                ForEach(months) { month in
                    Button {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.45)) {
                            onSelect(month.date)
                        }
                    } label: {
                        Text(month.title)
                            .font(.system(size: 12))
                            .foregroundStyle(month.date == selectedMonth
                                ? Color(red: 0.38, green: 0.45, blue: 0.58)
                                : Color(red: 0.57, green: 0.63, blue: 0.73))
                            .frame(maxWidth: .infinity, minHeight: 32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(month.date.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "pt_BR"))))
                    .accessibilityValue(Money.format(Money.amount(fromCents: month.totalCents)))
                    .accessibilityAddTraits(month.date == selectedMonth ? .isSelected : [])
                }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: levels)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: selectedMonth)
    }
}

/// Five weekly amounts are interpolated together, so the curve morphs rather than being replaced.
private struct PurchaseWave: Shape {
    var a: CGFloat
    var b: CGFloat
    var c: CGFloat
    var d: CGFloat
    var e: CGFloat
    let filled: Bool

    init(levels: [CGFloat], filled: Bool) {
        a = levels[0]; b = levels[1]; c = levels[2]; d = levels[3]; e = levels[4]
        self.filled = filled
    }

    typealias Pair = AnimatablePair<CGFloat, CGFloat>
    typealias Quad = AnimatablePair<Pair, Pair>

    var animatableData: AnimatablePair<Quad, CGFloat> {
        get { .init(.init(.init(a, b), .init(c, d)), e) }
        set {
            a = newValue.first.first.first
            b = newValue.first.first.second
            c = newValue.first.second.first
            d = newValue.first.second.second
            e = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let points = [a, b, c, d, e].enumerated().map { index, value in
            CGPoint(x: rect.width * CGFloat(index) / 4,
                    y: rect.height * (1 - value * 0.8) - 6)
        }
        var path = Path()
        path.move(to: points[0])
        for index in 1..<points.count {
            let previous = points[index - 1]
            let current = points[index]
            let midpoint = (previous.x + current.x) / 2
            path.addCurve(to: current,
                          control1: CGPoint(x: midpoint, y: previous.y),
                          control2: CGPoint(x: midpoint, y: current.y))
        }
        if filled {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

struct AnimatedLimitSlider: View {
    @Binding var cents: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isEditing = false

    private var progress: CGFloat {
        CGFloat((cents - 100) / Double(CardCreditLimit.maximumCents - 100))
    }

    var body: some View {
        // Keep the native slider continuous: thousands of discrete steps can
        // stall UIKit layout. Round the monetary value in the binding instead.
        Slider(value: Binding(
            get: { Double(progress) },
            set: { position in
                let amount = 100 + position * Double(CardCreditLimit.maximumCents - 100)
                cents = min(Double(CardCreditLimit.maximumCents), max(100, (amount / 100).rounded() * 100))
            }
        ), in: 0...1) {
            Text("Novo limite do cartão")
        } onEditingChanged: { isEditing = $0 }
        .tint(.clear)
        .overlay {
            GeometryReader { geometry in
                let trackWidth = max(geometry.size.width - 28, 0)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(red: 0.85, green: 0.75, blue: 1))
                        .frame(width: trackWidth, height: 8)
                        .offset(x: 14)
                    Capsule().fill(LinearGradient(colors: [.purple, Color(red: 0.43, green: 0.02, blue: 1)],
                                                 startPoint: .leading, endPoint: .trailing))
                        .frame(width: trackWidth * progress, height: 8)
                        .offset(x: 14)
                    Circle().fill(.white)
                        .overlay(Circle().stroke(Color.purple.opacity(0.6), lineWidth: 1))
                        .overlay(Circle().fill(Color(red: 0.45, green: 0.02, blue: 1)).padding(8))
                        .shadow(color: .purple.opacity(0.3), radius: 5, y: 3)
                        .frame(width: 28, height: 28)
                        .offset(x: trackWidth * progress)
                }
                .frame(maxHeight: .infinity)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .frame(height: 44)
        .animation(reduceMotion || isEditing ? nil : .easeInOut(duration: 0.25), value: cents)
        .accessibilityValue(Money.format(Money.amount(fromCents: Int(cents))))
    }
}
