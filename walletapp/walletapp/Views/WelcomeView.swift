import SwiftUI

struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 54))
                .foregroundStyle(Color(red: 0.44, green: 0.20, blue: 0.73))

            Text("Olá, você está logado")
                .font(.title2.weight(.semibold))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
        .navigationTitle("Wallet App")
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        WelcomeView()
    }
}
