//
//  AnimatedBackground.swift
//  walletapp
//
//  Created by Italo Rocha on 01/12/26.
//


import SwiftUI

struct AnimatedBackground: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @State private var startDate = Date()

    // Configuracoes da animacao
    private let duration: Double = 4
    private let waveIntensity: Double = 0.40

    private let deepPurple = Color(
        red: 77 / 255.0,
        green: 13 / 255.0,
        blue: 176 / 255.0
    )

    private let brightPurple = Color(
        red: 161 / 255.0,
        green: 60 / 255.0,
        blue: 218 / 255.0
    )

    private let violet = Color(
        red: 142 / 255.0,
        green: 45 / 255.0,
        blue: 211 / 255.0
    )

    var body: some View {

        TimelineView(
            .animation(
                minimumInterval: 1.0 / 30.0,
                paused: reduceMotion
            )
        ) { timeline in

            GeometryReader { geometry in

                let time = reduceMotion
                    ? 0
                    : timeline.date.timeIntervalSince(startDate)

                let width = geometry.size.width
                let height = geometry.size.height

                let gradientProgress = progress(
                    time: time,
                    duration: duration
                )

                let topProgress = progress(
                    time: time,
                    duration: duration
                )

                let bottomProgress = progress(
                    time: time,
                    duration: duration * 1.25
                )

                let middleProgress = progress(
                    time: time,
                    duration: duration * 1.5
                )

                ZStack {

                    // CAMADA 1 - Fundo principal

                    deepPurple

                    LinearGradient(
                        colors: [
                            AppColors.primary,
                            deepPurple,
                            violet
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // CAMADA 2 - Iluminacao animada

                    RadialGradient(
                        colors: [
                            brightPurple.opacity(0.8),
                            Color.clear
                        ],
                        center: UnitPoint(
                            x: 0.08 + gradientProgress * 0.30,
                            y: 0.08 + gradientProgress * 0.18
                        ),
                        startRadius: 0,
                        endRadius: width * 0.95
                    )

                    RadialGradient(
                        colors: [
                            violet.opacity(0.85),
                            Color.clear
                        ],
                        center: UnitPoint(
                            x: 0.92 - gradientProgress * 0.30,
                            y: 0.95 - gradientProgress * 0.15
                        ),
                        startRadius: 0,
                        endRadius: width * 1.10
                    )

                    // CAMADA 3 - Ondas abstratas

                    ZStack {

                        topWaves
                            .scaleEffect(
                                1 + 0.13 * topProgress,
                                anchor: .topLeading
                            )
                            .rotationEffect(
                                .degrees(-7 + 20 * topProgress),
                                anchor: .topLeading
                            )
                            .offset(
                                x: width * (
                                    -0.05 + 0.157 * topProgress
                                ),
                                y: height * (
                                    -0.038 + 0.123 * topProgress
                                )
                            )

                        middleWaves
                            .offset(
                                x: width * (
                                    -0.083 + 0.183 * middleProgress
                                )
                            )

                        bottomWaves
                            .scaleEffect(
                                1 + 0.10 * bottomProgress,
                                anchor: .bottomTrailing
                            )
                            .rotationEffect(
                                .degrees(4 - 18 * bottomProgress),
                                anchor: .bottomTrailing
                            )
                            .offset(
                                x: width * (
                                    0.04 - 0.173 * bottomProgress
                                ),
                                y: height * (
                                    0.038 - 0.131 * bottomProgress
                                )
                            )
                    }

                    // Equivalente ao controle de 40%
                    
                    .opacity(waveIntensity / 0.60)
                }
                .frame(width: width, height: height)
                .clipped()
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - Onda superior

    private var topWaves: some View {

        ZStack {

            NuboWaveShape(
                style: .top,
                isFilled: true
            )
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: 0xD49AFF).opacity(0.48),
                        Color(hex: 0xA34BEF).opacity(0.02)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            NuboWaveShape(
                style: .top,
                isFilled: false
            )
            .stroke(
                LinearGradient(
                    colors: [
                        Color(hex: 0xE8C5FF).opacity(0.7),
                        Color(hex: 0xC47AFF).opacity(0.02)
                    ],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                ),
                lineWidth: 1.5
            )

            NuboWaveShape(
                style: .topSecondary,
                isFilled: true
            )
            .fill(
                Color(hex: 0xCA86FF).opacity(0.08)
            )
        }
    }

    // MARK: - Onda central

    private var middleWaves: some View {

        NuboWaveShape(
            style: .middle,
            isFilled: true
        )
        .fill(
            Color(hex: 0xA85AF6).opacity(0.055)
        )
    }

    // MARK: - Onda inferior

    private var bottomWaves: some View {

        ZStack {

            NuboWaveShape(
                style: .bottom,
                isFilled: true
            )
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: 0xBD62FA).opacity(0.35),
                        Color(hex: 0xD8AEFF).opacity(0.02)
                    ],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )

            NuboWaveShape(
                style: .bottom,
                isFilled: false
            )
            .stroke(
                LinearGradient(
                    colors: [
                        Color(hex: 0xE8C5FF).opacity(0.7),
                        Color(hex: 0xC47AFF).opacity(0.02)
                    ],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                ),
                lineWidth: 1.2
            )

            NuboWaveShape(
                style: .bottomSecondary,
                isFilled: true
            )
            .fill(
                Color(hex: 0xBE60FF).opacity(0.17)
            )
        }
    }

    // MARK: - Movimento continuo

    private func progress(
        time: Double,
        duration: Double
    ) -> Double {

        let angle = Double.pi * time / duration

        return (1 - cos(angle)) / 2
    }
}

// MARK: - Estilos das ondas

private enum NuboWaveStyle {

    case top
    case topSecondary
    case middle
    case bottom
    case bottomSecondary
}

// MARK: - Formas organicas

private struct NuboWaveShape: Shape {

    let style: NuboWaveStyle
    let isFilled: Bool

    func path(in rect: CGRect) -> Path {

        let sx = rect.width / 300
        let sy = rect.height / 650

        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {

            CGPoint(
                x: x * sx,
                y: y * sy
            )
        }

        var path = Path()

        switch style {

        case .top:

            path.move(to: point(-90, 305))

            path.addCurve(
                to: point(170, 25),
                control1: point(50, 200),
                control2: point(65, 110)
            )

            path.addCurve(
                to: point(380, -130),
                control1: point(275, -60),
                control2: point(280, -70)
            )

            if isFilled {

                path.addLine(to: point(-90, -130))
                path.closeSubpath()
            }

        case .topSecondary:

            path.move(to: point(-100, 340))

            path.addCurve(
                to: point(200, 45),
                control1: point(60, 240),
                control2: point(95, 125)
            )

            path.addCurve(
                to: point(400, -100),
                control1: point(305, -35),
                control2: point(300, -30)
            )

            path.addLine(to: point(-100, -150))
            path.closeSubpath()

        case .middle:

            path.move(to: point(380, -80))

            path.addCurve(
                to: point(160, 370),
                control1: point(140, 40),
                control2: point(300, 180)
            )

            path.addCurve(
                to: point(-100, 600),
                control1: point(20, 560),
                control2: point(0, 550)
            )

            path.addLine(to: point(-100, 800))
            path.addLine(to: point(400, 800))
            path.closeSubpath()

        case .bottom:

            path.move(to: point(-100, 750))

            path.addCurve(
                to: point(230, 490),
                control1: point(70, 620),
                control2: point(170, 610)
            )

            path.addCurve(
                to: point(400, 270),
                control1: point(290, 370),
                control2: point(330, 300)
            )

            if isFilled {

                path.addLine(to: point(400, 800))
                path.closeSubpath()
            }

        case .bottomSecondary:

            path.move(to: point(-100, 790))

            path.addCurve(
                to: point(270, 510),
                control1: point(80, 665),
                control2: point(210, 640)
            )

            path.addCurve(
                to: point(400, 350),
                control1: point(330, 380),
                control2: point(365, 380)
            )

            path.addLine(to: point(400, 800))
            path.closeSubpath()
        }

        return path
    }
}

// MARK: - Conversao de cores HEX

private extension Color {

    init(hex: UInt32) {

        self.init(
            red: Double((hex >> 16) & 255) / 255,
            green: Double((hex >> 8) & 255) / 255,
            blue: Double(hex & 255) / 255
        )
    }
}

#Preview {

    AnimatedBackground()
}
