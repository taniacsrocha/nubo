//
//  SocialLoginButton.swift
//  walletapp
//
//  Created by Italo Rocha on 28/11/26.
//


import SwiftUI

struct SocialLoginButton: View {

    let provider: String

    var isLoading: Bool = false
    var loadingText: String = "Aguarde..."

    let action: () -> Void

    private var isGoogle: Bool {
        provider == "Google"
    }

    var body: some View {

        Button(action: action) {

            HStack(spacing: 10) {

                if isLoading {

                    ProgressView()
                        .tint(.gray)

                    Text(loadingText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                } else {

                    if isGoogle {

                        Image("google_logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 21, height: 21)

                    } else {

                        Image(systemName: "apple.logo")
                            .font(.system(size: 21))
                    }

                    Text(provider)
                }
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(
                isGoogle ? Color.black : Color.white
            )
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                isGoogle ? Color.white : Color.black
            )
            .clipShape(Capsule())
            .shadow(
                color: .black.opacity(0.08),
                radius: 6,
                x: 0,
                y: 3
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

#Preview {

    HStack {

        SocialLoginButton(provider: "Google") {}

        SocialLoginButton(provider: "Apple") {}
    }
    .padding(24)
}
