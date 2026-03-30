import SwiftUI

struct ContentView: View {
    @State private var isSplashScreenActive = true
    
    var body: some View {
        ZStack {
            if isSplashScreenActive {
                SplashScreen()
                    .transition(.opacity.combined(with: .scale(scale: 1.05)))
            } else {
                HomeView()
                    .preferredColorScheme(.dark)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.8), value: isSplashScreenActive)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation {
                    isSplashScreenActive = false
                }
            }
        }
    }
}
