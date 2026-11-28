//
//  PrimaryButton.swift
//  walletapp
//
//  Created by Italo Rocha on 28/11/26.
//


import SwiftUI

struct PrimaryButton: View {

    let title: String
    var backgroundColor: Color = AppColors.primary
    var textColor: Color = .white
    var icon: String? = nil

    let action: () -> Void

    var body: some View {

        Button(action: action) {

            HStack(spacing: 12) {

                Text(title)
                    .font(.system(size: 16, weight: .semibold))

                if let icon {
                    Image(systemName: icon)
                }
            }
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(backgroundColor)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {

    VStack(spacing: 20) {

        PrimaryButton(title: "Login") {}

        PrimaryButton(title: "Cadastre-se") {}

        PrimaryButton(
            title: "Começar",
            backgroundColor: .white,
            textColor: AppColors.primary,
            icon: "arrow.right"
        ) {}
    }
    .padding(30)
    .background(Color.gray.opacity(0.15))
}
