import SwiftUI

struct HomeView: View {
    @State private var showSimulator = false
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    @State private var floatingNeurons: [FloatingNeuron] = []
    
    struct FloatingNeuron: Identifiable {
        let id = UUID()
        var position: CGPoint
        let radius: CGFloat
        let color: Color
        let speed: Double
        let phase: Double
    }
    
    @AppStorage("hasSeenWelcomeFlashCard") private var hasSeenWelcomeFlashCard = false
    @State private var showWelcomeFlashCard = false
    
    var body: some View {
        if showSimulator {
            if #available(iOS 17.0, *) {
                BrainCanvasView()
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            } else {
                // Fallback on earlier versions
            }
        } else {
            GeometryReader { geometry in
                if #available(iOS 17.0, *) {
                    ZStack {
                        // Background
                        AnimatedGradientBackground()
                        
                        // Floating demo neurons
                        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                            let time = timeline.date.timeIntervalSinceReferenceDate
                            
                            Canvas { context, size in
                                for neuron in floatingNeurons {
                                    let x = neuron.position.x + sin(time * neuron.speed + neuron.phase) * 30
                                    let y = neuron.position.y + cos(time * neuron.speed * 0.7 + neuron.phase) * 20
                                    
                                    // Outer glow
                                    let glowRect = CGRect(
                                        x: x - neuron.radius * 2,
                                        y: y - neuron.radius * 2,
                                        width: neuron.radius * 4,
                                        height: neuron.radius * 4
                                    )
                                    context.fill(
                                        Path(ellipseIn: glowRect),
                                        with: .color(neuron.color.opacity(0.08))
                                    )
                                    
                                    // Core
                                    let coreRect = CGRect(
                                        x: x - neuron.radius,
                                        y: y - neuron.radius,
                                        width: neuron.radius * 2,
                                        height: neuron.radius * 2
                                    )
                                    context.fill(
                                        Path(ellipseIn: coreRect),
                                        with: .color(neuron.color.opacity(0.2))
                                    )
                                }
                            }
                        }
                        
                        // Content
                        VStack(spacing: 32) {
                            Spacer()
                            
                            // Logo / Icon
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.3),
                                                Color.clear
                                            ],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: 60
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 52, weight: .thin))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.4, green: 0.7, blue: 1.0),
                                                Color(red: 0.6, green: 0.4, blue: 1.0)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                            .opacity(titleOpacity)
                            
                            // Title
                            VStack(spacing: 12) {
                                Text("Brain Wiring")
                                    .font(.system(size: 42, weight: .bold, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [
                                                .white,
                                                Color(red: 0.7, green: 0.85, blue: 1.0)
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                
                                Text("Simulator")
                                    .font(.system(size: 42, weight: .bold, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.3, green: 0.8, blue: 1.0),
                                                Color(red: 0.5, green: 0.4, blue: 1.0)
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            }
                            .opacity(titleOpacity)
                            
                            // Subtitle
                            Text("Build tiny neural circuits and watch signals travel.")
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.6))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                                .opacity(subtitleOpacity)
                            
                            Spacer()
                            
                            // Start button
                            Button {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                    showSimulator = true
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Text("Start Building")
                                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 36)
                                .padding(.vertical, 16)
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
                                        .shadow(color: Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.4), radius: 20, y: 5)
                                )
                            }
                            .buttonStyle(.plain)
                            .opacity(buttonOpacity)
                            
                            Spacer()
                                .frame(height: 60)
                        }
                        .frame(maxWidth: .infinity)
                        
                        if showWelcomeFlashCard {
                            WelcomeFlashCardView(isPresented: $showWelcomeFlashCard)
                                .transition(.opacity.combined(with: .scale(scale: 0.9)))
                                .zIndex(100)
                        }
                    }
                    .onAppear {
                        setupFloatingNeurons(in: geometry.size)
                        animateEntrance()
                        
                        if !hasSeenWelcomeFlashCard {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                    showWelcomeFlashCard = true
                                }
                            }
                        }
                    }
                    .onChange(of: showWelcomeFlashCard) { _, newValue in
                        if newValue == false {
                            hasSeenWelcomeFlashCard = true
                        }
                    }
                } else {
                    // Fallback on earlier versions
                }
            }
        }
    }
    
    private func setupFloatingNeurons(in size: CGSize) {
        let colors: [Color] = [
            Color(red: 0.3, green: 0.5, blue: 1.0),
            Color(red: 0.4, green: 0.8, blue: 0.9),
            Color(red: 0.5, green: 0.3, blue: 0.9),
            Color(red: 0.3, green: 0.7, blue: 0.6),
            Color(red: 0.6, green: 0.4, blue: 1.0)
        ]
        
        floatingNeurons = (0..<8).map { i in
            FloatingNeuron(
                position: CGPoint(
                    x: CGFloat.random(in: 50...size.width - 50),
                    y: CGFloat.random(in: 50...size.height - 50)
                ),
                radius: CGFloat.random(in: 12...28),
                color: colors[i % colors.count],
                speed: Double.random(in: 0.3...0.8),
                phase: Double(i) * 1.2
            )
        }
    }
    
    private func animateEntrance() {
        withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
            titleOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.8).delay(0.5)) {
            subtitleOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.8).delay(0.8)) {
            buttonOpacity = 1.0
        }
    }
}
