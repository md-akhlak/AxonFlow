import SwiftUI

struct SplashScreen: View {
    
    var body: some View {
        ZStack {
            // Background
            AnimatedGradientBackground()
            
            VStack(spacing: AppSpacing.xxl) {
                // App Icon Box
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.xLarge, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .frame(width: 140, height: 140)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.xLarge, style: .continuous)
                                .stroke(AppColor.neuronCyan, lineWidth: 2)
                        )
                        .shadow(color: AppColor.neuronCyan.opacity(0.4), radius: 15)
                        
                    Image("SplashIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(color: AppColor.neuronCyan.opacity(0.3), radius: 10)
                }
                
                // Typography
                VStack(spacing: AppSpacing.sm) {
                    Text("AxonFlow")
                        .font(.system(size: 54, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppColor.titleGradient)
                        .shadow(color: AppColor.neuronCyan.opacity(0.5), radius: 10)
                        
                    Text("Neural Wiring Simulator")
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundStyle(AppColor.textTertiary)
                        .tracking(3.0)
                }
                .opacity(0.9)
            }
        }
    }
}

#Preview {
    SplashScreen()
}
