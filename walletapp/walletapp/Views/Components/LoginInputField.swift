//
//  LoginInputField.swift
//  walletapp
//
//  Created by Italo Rocha on 28/11/26.
//


import SwiftUI

struct LoginInputField: View {

    let title: String
    let icon: String

    @Binding var text: String

    var isPassword: Bool = false

    @Binding var isPasswordVisible: Bool

    var keyboardType: UIKeyboardType = .default

    var body: some View {

        HStack(spacing: 16) {

            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(AppColors.textSecondary)
                .frame(width: 22)

            Group {

                if isPassword && !isPasswordVisible {

                    SecureField(title, text: $text)

                } else {

                    TextField(title, text: $text)
                        .keyboardType(keyboardType)
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .font(.system(size: 15))
            .foregroundStyle(AppColors.textPrimary)

            if isPassword {

                Button {

                    isPasswordVisible.toggle()

                } label: {

                    Image(
                        systemName: isPasswordVisible
                        ? "eye"
                        : "eye.slash"
                    )
                    .foregroundStyle(AppColors.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isPasswordVisible
                    ? "Ocultar senha"
                    : "Mostrar senha"
                )
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 54)
        .background(AppColors.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
