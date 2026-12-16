import SwiftUI

struct ContentView: View {
    @State private var hasStarted = false

    var body: some View {
        if hasStarted {
            LoginView {
                hasStarted = false
            }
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
