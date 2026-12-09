import SwiftUI

struct TransactionMerchantLogo: View {
    let domain: String?
    let assetName: String?

    var body: some View {
        Group {
            if let domain, let url = URL(string: "https://logos.hunter.io/\(domain)") {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                    } else if phase.error != nil {
                        fallbackLogo
                    } else {
                        ProgressView()
                    }
                }
            } else {
                fallbackLogo
            }
        }
        .frame(width: 44, height: 44)
    }

    @ViewBuilder
    private var fallbackLogo: some View {
        if let assetName {
            Image(assetName)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: "creditcard.fill")
                .resizable()
                .scaledToFit()
                .padding(9)
                .foregroundStyle(AppColors.primary)
        }
    }
}
