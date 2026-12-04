import SwiftUI

struct ContentView: View {
    @State private var hasStarted = false

    var body: some View {
        if hasStarted {
            LoginView()
        } else {
            OnboardingView {
                hasStarted = true
            }
        }
    }
}

#Preview {
    ContentView()
}
