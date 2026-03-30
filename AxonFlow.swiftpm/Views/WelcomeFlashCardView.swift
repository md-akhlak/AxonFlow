import SwiftUI

struct WelcomeFlashCardView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    private let cards = [
        (
            icon: "brain.head.profile",
            title: "Welcome to NeuroLab",
            description: "Build tiny neural circuits and watch signals travel. Learn how the brain processes information.",
            color: Color(red: 0.3, green: 0.6, blue: 1.0)
        ),
        (
            icon: "plus.circle.fill",
            title: "Add & Connect",
            description: "Tap the Add button to place neurons. Use the Connect tool to link them together and build pathways.",
            color: Color(red: 0.4, green: 0.8, blue: 0.9)
        ),
        (
            icon: "bolt.fill",
            title: "Fire Signals",
            description: "Tap a neuron to fire an action potential. Watch the electrical signal travel across synapses to excite or inhibit other neurons.",
            color: Color(red: 1.0, green: 0.7, blue: 0.2)
        ),
        (
            icon: "arrow.up.right.circle.fill",
            title: "Neuroplasticity",
            description: "As connections are used repeatedly, they grow stronger and faster — just like a real brain learning a new skill.",
            color: Color(red: 0.3, green: 0.9, blue: 0.6)
        ),
        (
            icon: "moon.stars.fill",
            title: "Sleep & Prune",
            description: "Use the Sleep button to consolidate memory. Strong connections are saved, while weak, unused ones are pruned away.",
            color: Color(red: 0.5, green: 0.4, blue: 0.9)
        )
    ]
    
    var body: some View {
        ZStack {
            // Dark overlay
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Flash Card Content
                TabView(selection: $currentPage) {
                    ForEach(0..<cards.count, id: \.self) { index in
                        cardView(for: cards[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(height: 380)
                
                // Get Started Button
                Button {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                } label: {
                    Text(currentPage == cards.count - 1 ? "Get Started" : "Skip")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [AppColor.neuronCyan, AppColor.accentGreen],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: AppColor.neuronCyan.opacity(0.4), radius: 10, y: 5)
                        )
                }
                .padding(.horizontal, 40)
                .buttonStyle(.plain)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 32)
                            .strokeBorder(Color.white.opacity(0.15), lineWidth: 1.5)
                    )
            )
            .shadow(color: .black.opacity(0.5), radius: 30, y: 15)
            .padding(40)
            .frame(maxWidth: 500)
        }
    }
    
    private func cardView(for card: (icon: String, title: String, description: String, color: Color)) -> some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(card.color.opacity(0.15))
                    .frame(width: 100, height: 100)
                
                Image(systemName: card.icon)
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(card.color)
            }
            .padding(.bottom, 8)
            
            Text(card.title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            
            Text(card.description)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 20)
                
            Spacer()
        }
        .padding(.top, 20)
    }
}
