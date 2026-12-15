import SwiftUI

struct AddWalletCardSheet: View {
    let isVirtual: Bool
    let defaultBrand: CardBrand
    let isSaving: Bool
    let onSave: (NewWalletCard) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var holderName = ""
    @State private var number = ""
    @State private var expiryMonth = ""
    @State private var expiryYear = ""
    @State private var cvv = ""

    private var cardDigits: String {
        String(number.filter(\.isNumber).prefix(19))
    }

    private var parsedExpiry: (month: Int, year: Int)? {
        guard let month = Int(expiryMonth),
              var year = Int(expiryYear),
              (1...12).contains(month),
              expiryYear.count == 2 || expiryYear.count == 4 else {
            return nil
        }
        if year < 100 { year += 2000 }
        guard year >= 2000 else { return nil }
        return (month, year)
    }

    private var canSave: Bool {
        (12...19).contains(cardDigits.count)
            && !holderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && parsedExpiry != nil
            && (3...4).contains(cvv.filter(\.isNumber).count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 16) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppColors.primary)
                    .frame(minHeight: 44)

                    Text("Cadastrar cartão")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppColors.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                }
                .padding(.top, 12)

                inputField("Nome do titular", text: $holderName)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)

                inputField("Número do cartão", text: $number)
                    .keyboardType(.numberPad)
                    .onChange(of: number) { _, value in
                        number = String(value.filter(\.isNumber).prefix(19))
                    }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Data de validade")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    HStack(spacing: 10) {
                        TextField("MM", text: $expiryMonth)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .frame(width: 72)
                            .onChange(of: expiryMonth) { _, value in
                                expiryMonth = String(value.filter(\.isNumber).prefix(2))
                            }
                        Text("/")
                            .foregroundStyle(.secondary)
                        TextField("AAAA", text: $expiryYear)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .frame(width: 88)
                            .onChange(of: expiryYear) { _, value in
                                expiryYear = String(value.filter(\.isNumber).prefix(4))
                            }
                        Spacer()
                    }
                    .font(.title3)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 56)
                    .background(AppColors.inputBackground, in: RoundedRectangle(cornerRadius: 12))
                }

                inputField("CVV", text: $cvv, isSecure: true)
                    .keyboardType(.numberPad)
                    .onChange(of: cvv) { _, value in
                        cvv = String(value.filter(\.isNumber).prefix(4))
                    }

                GeometryReader { geometry in
                    Button {
                        guard let expiry = parsedExpiry else { return }
                        let brand = detectedBrand(for: cardDigits)
                        onSave(NewWalletCard(
                            brand: brand.rawValue,
                            number: cardDigits,
                            holderName: holderName.trimmingCharacters(in: .whitespacesAndNewlines),
                            bank: "Nubo Bank",
                            expiryMonth: expiry.month,
                            expiryYear: expiry.year,
                            cvv: String(cvv.filter(\.isNumber)),
                            isVirtual: isVirtual
                        ))
                    } label: {
                        HStack(spacing: 8) {
                            if isSaving {
                                ProgressView().tint(.white)
                            }
                            Text(isSaving ? "Salvando..." : "Salvar")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: (geometry.size.width - 4) / 2, height: 44)
                        .background(AppColors.primary, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canSave || isSaving)
                    .opacity(!canSave || isSaving ? 0.6 : 1)
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 44)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(.white)
        .presentationDragIndicator(.visible)
    }

    private func inputField(
        _ title: String,
        text: Binding<String>,
        isSecure: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(AppColors.textPrimary)
            Group {
                if isSecure {
                    SecureField(title, text: text)
                } else {
                    TextField(title, text: text)
                }
            }
            .font(.title3)
            .padding(.horizontal, 14)
            .frame(minHeight: 56)
            .background(AppColors.inputBackground, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func detectedBrand(for digits: String) -> CardBrand {
        switch digits.first {
        case "4":
            .visa
        case "2", "5":
            .mastercard
        default:
            defaultBrand
        }
    }
}

struct YourCardView: View {
    let confirmation: WalletCardConfirmation
    @Binding var requestNotice: CardRequestNotice?

    init(confirmation: WalletCardConfirmation, requestNotice: Binding<CardRequestNotice?> = .constant(nil)) {
        self.confirmation = confirmation
        self._requestNotice = requestNotice
    }
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppColors.primary)
                            .frame(width: 42, height: 42)
                            .overlay(Circle().stroke(AppColors.primary, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Voltar")
                    Spacer()
                }
                .padding(.top, 12)

                Spacer(minLength: 24)

                Text("Seu cartão")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)

                Spacer(minLength: 32)

                WalletCardFlip(card: confirmation.card, aspectRatio: 0.65) {
                    confirmationCard
                }
                    .frame(maxWidth: min(geometry.size.width * 0.60, 280))
                    .padding(.horizontal, 24)

                Spacer(minLength: 36)

                Text("Um novo cartão\nà sua carteira para facilitar a sua vida")
                    .font(.system(size: 17, weight: .regular))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AppColors.textPrimary)
                    .padding(.horizontal, 24)

                Spacer(minLength: 32)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 20)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .modifier(CardRequestNoticeModifier(notice: $requestNotice))
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
    }

    private var confirmationCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(confirmation.bank)
                .font(.system(size: 15, weight: .bold))

            HStack {
                Image("settings_chip")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 42, height: 38)
                Spacer()
                Image("contactless")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 40, height: 40)
            }
            .padding(.top, 36)

            Spacer(minLength: 36)

            Text(confirmation.number)
                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            Spacer(minLength: 36)

            HStack(alignment: .bottom, spacing: 8) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Nome titular")
                        .font(.system(size: 8))
                    Text(confirmation.holderName)
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Data expiração")
                        .font(.system(size: 8))
                    Text(confirmation.expiry)
                        .font(.system(size: 10, weight: .semibold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if confirmation.brand.lowercased() == "mastercard" {
                    Image("mastercard_logo")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 40, height: 28)
                } else if confirmation.brand.lowercased() == "visa" {
                    Image("settings_visa")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 28)
                } else {
                    Text(confirmation.brand.uppercased())
                        .font(.system(size: 12, weight: .heavy))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
            .background(.black.opacity(0.45))
            .padding(.horizontal, -20)
            .padding(.bottom, -20)
        }
        .foregroundStyle(.white)
        .padding(20)
        .background {
            WalletCardBackground(cardID: confirmation.id)
        }
        .aspectRatio(0.65, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .shadow(color: AppColors.primary.opacity(0.22), radius: 16, x: 0, y: 10)
    }
}

private struct ConfirmationChip: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 7)
            .fill(Color(red: 1, green: 0.82, blue: 0.46))
            .overlay {
                GeometryReader { geometry in
                    Path { path in
                        let width = geometry.size.width
                        let height = geometry.size.height
                        path.move(to: CGPoint(x: 0, y: height / 2))
                        path.addLine(to: CGPoint(x: width, y: height / 2))
                        path.move(to: CGPoint(x: width / 2, y: 0))
                        path.addLine(to: CGPoint(x: width / 2, y: height))
                        path.move(to: CGPoint(x: width * 0.28, y: 0))
                        path.addLine(to: CGPoint(x: width * 0.28, y: height))
                        path.move(to: CGPoint(x: width * 0.72, y: 0))
                        path.addLine(to: CGPoint(x: width * 0.72, y: height))
                    }
                    .stroke(AppColors.primary.opacity(0.8), lineWidth: 1.5)
                }
                .padding(7)
            }
            .accessibilityHidden(true)
    }
}
