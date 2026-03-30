import SwiftUI

@available(iOS 17.0, *)
struct SuccessOverlayView: View {
    let challenge: Challenge
    let onDismiss: () -> Void
    
    @State private var glowScale: CGFloat = 0.5
    @State private var glowOpacity: Double = 0.0
    @State private var contentOpacity: Double = 0.0
    @State private var trophyScale: CGFloat = 0.3
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            // Glow wave
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.3, green: 0.95, blue: 1.0).opacity(0.3),
                            Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 300
                    )
                )
                .scaleEffect(glowScale)
                .opacity(glowOpacity)
            
            // Content card
            VStack(spacing: 24) {
                // Trophy
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.15))
                        .frame(width: 90, height: 90)
                    
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.85, blue: 0.3),
                                    Color(red: 1.0, green: 0.6, blue: 0.2)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .scaleEffect(trophyScale)
                
                VStack(spacing: 8) {
                    Text("Challenge Complete!")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(red: 0.8, green: 0.9, blue: 1.0)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    Text(challenge.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(red: 0.3, green: 0.8, blue: 1.0))
                }
                
                // Explanation
                Text(challenge.explanation)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 8)
                
                // Dismiss button
                Button {
                    onDismiss()
                } label: {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.3, green: 0.5, blue: 1.0),
                                            Color(red: 0.5, green: 0.3, blue: 0.9)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(32)
            .frame(maxWidth: 420)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.3),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.15), radius: 30, y: 5)
            .opacity(contentOpacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                glowScale = 3.0
                glowOpacity = 1.0
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2)) {
                trophyScale = 1.0
                contentOpacity = 1.0
            }
            // Fade out glow
            withAnimation(.easeIn(duration: 1.0).delay(1.0)) {
                glowOpacity = 0.0
            }
        }
    }
}
