import SwiftUI

struct LearningOverlayView: View {
    @Binding var isPresented: Bool
    @State private var currentPage: Int = 0
    
    private let cards: [(icon: String, title: String, description: String, color: Color)] = [
        (
            "circle.circle.fill",
            "What is a Neuron?",
            "A neuron is a tiny cell that sends electrical signals to other neurons. Your brain has about 86 billion of them! Each neuron can receive signals and, when enough energy builds up, fire its own signal to others.",
            Color(red: 0.3, green: 0.5, blue: 1.0)
        ),
        (
            "point.topleft.down.to.point.bottomright.curvepath.fill",
            "What is a Synapse?",
            "A synapse is the connection between two neurons. It's like a tiny bridge that lets electrical signals jump from one neuron to another. Signals can only flow in one direction through a synapse.",
            Color(red: 0.4, green: 0.8, blue: 0.6)
        ),
        (
            "gauge.with.dots.needle.33percent",
            "What is a Threshold?",
            "Every neuron has a threshold — think of it like a \"tipping point.\" The neuron collects tiny charges from its neighbors. When those charges add up past the threshold, the neuron fires!",
            Color(red: 1.0, green: 0.7, blue: 0.2)
        ),
        (
            "bolt.fill",
            "How Neurons Fire",
            "When a neuron fires, it sends a quick electrical pulse through all its outgoing synapses. Each connected neuron receives a small charge. If enough charge builds up, a chain reaction starts — just like real brains!",
            Color(red: 0.3, green: 0.95, blue: 1.0)
        ),
        (
            "hand.raised.fill",
            "What is Inhibition?",
            "Some neurons reduce signals instead of increasing them. These inhibitory connections (shown in red) send negative charge, making it harder for the target neuron to fire. This is how your brain filters out noise and controls activity!",
            Color(red: 1.0, green: 0.4, blue: 0.4)
        ),
        (
            "brain.fill",
            "Neuroplasticity",
            "Your brain is constantly changing! When neurons fire together frequently, their connection becomes stronger. This is called neuroplasticity and it's how we learn and form memories. 'Neurons that fire together, wire together!'",
            Color(red: 0.8, green: 0.4, blue: 0.8)
        ),
        (
            "waveform.path.ecg",
            "Brain States",
            "Your brain operates differently depending on what you're doing. During deep sleep, neurons fire slowly and rhythmically in large groups. When you're focused or learning, they fire rapidly in complex patterns!",
            Color(red: 0.4, green: 0.6, blue: 1.0)
        ),
        (
            "scale.3d",
            "Synaptic Weight",
            "Not all connections are equal. A synapse can have a 'weight' that determines how much charge it passes along. Stronger weights mean a bigger charge! Over time, these weights adjust based on your brain's activity.",
            Color(red: 1.0, green: 0.5, blue: 0.3)
        )
    ]
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                }
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundStyle(.white.opacity(0.8))
                    
                    Text("Learn About Neurons")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            isPresented = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
                
                // Card
                TabView(selection: $currentPage) {
                    ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                        learningCard(
                            icon: card.icon,
                            title: card.title,
                            description: card.description,
                            color: card.color
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(height: 300)
                
                // Interactive hint
                HStack(spacing: 6) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.4))
                    Text("Tap neurons in the simulator to see them fire!")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.4))
                }
                
                // Navigation hint
                Text("Swipe to learn more • Tap outside to close")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(28)
            .frame(maxWidth: 520)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.2),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
            .padding(40)
        }
        .transition(.opacity.combined(with: .scale(scale: 0.9)))
    }
    
    private func learningCard(
        icon: String,
        title: String,
        description: String,
        color: Color
    ) -> some View {
        VStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 64, height: 64)
                
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundStyle(color)
            }
            
            // Title
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            // Description
            Text(description)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
    }
}
