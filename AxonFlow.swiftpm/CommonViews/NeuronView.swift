import SwiftUI

struct NeuronView: View {
    let neuron: Neuron
    let isSelected: Bool
    let isConnectionSource: Bool
    let isConnectingMode: Bool
    let isImmersionMode: Bool
    let canvasScale: CGFloat
    let onTap: () -> Void
    let onDrag: (CGPoint) -> Void
    let onLongPress: () -> Void
    
    @State private var isDragging: Bool = false
    @State private var isHolding: Bool = false
    @State private var showParticles: Bool = false
    @State private var particlePhase: CGFloat = 0
    @State private var pulsePhase: Bool = false
    @State private var idlePulse: Bool = false
    
    private let neuronRadius: CGFloat = 24
    private let particleCount: Int = 12
    
    var body: some View {
        if #available(iOS 17.0, *) {
            ZStack {
                // Outer ambient glow
                Circle()
                    .fill(glowColor.opacity(idlePulse ? 0.12 : 0.06))
                    .frame(width: neuronRadius * 4, height: neuronRadius * 4)
                    .blur(radius: 20)
                
                // Inner glow — intensifies when firing
                Circle()
                    .fill(glowColor.opacity(neuron.isFiring ? 0.45 : 0.12))
                    .frame(width: neuronRadius * 3, height: neuronRadius * 3)
                    .blur(radius: 12)
                
                // Charge fill radial gradient
                if neuron.currentCharge > 0 || neuron.isFiring {
                    let ratio = neuron.isFiring ? 1.0 : neuron.chargeRatio
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    chargeColor.opacity(0.7 * ratio),
                                    chargeColor.opacity(0.3 * ratio),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: neuronRadius * 1.2
                            )
                        )
                        .frame(width: neuronRadius * 2.4, height: neuronRadius * 2.4)
                }
                
                // Cooldown dimming overlay
                if neuron.isCoolingDown && !neuron.isFiring {
                    Circle()
                        .fill(Color.black.opacity(0.25))
                        .frame(width: neuronRadius * 2, height: neuronRadius * 2)
                }
                
                // Main neuron body
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                neuronColor.opacity(isImmersionMode ? 0.85 : 1.0),
                                neuronColor.opacity(isImmersionMode ? 0.75 : 0.8),
                                neuronColor.opacity(0.4)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: idlePulse ? neuronRadius * 1.05 : neuronRadius * 0.95
                        )
                    )
                    .frame(width: neuronRadius * 2, height: neuronRadius * 2)
                    .overlay(
                        // 3D Glass/Specular Highlight border
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.6), Color.white.opacity(0.0)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .overlay(
                        // Inner shadow for depth
                        Circle()
                            .stroke(neuronColor, lineWidth: 6)
                            .blur(radius: 5)
                            .mask(Circle())
                    )
                
                // Texture shader for immersion mode (Bio)
                if isImmersionMode {
                    // Cellular membrane texture
                    Circle()
                        .stroke(
                            style: StrokeStyle(lineWidth: 1.5, dash: [2, 3, 1, 5])
                        )
                        .foregroundStyle(Color.white.opacity(0.2))
                        .frame(width: neuronRadius * 2, height: neuronRadius * 2)
                        .rotationEffect(.degrees(idlePulse ? 15 : 0))
                    
                    // Small biological dendrite extensions
                    ForEach(0..<7) { i in
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [neuronColor.opacity(0.6), Color.clear],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(width: 3, height: 16)
                            .offset(y: -neuronRadius - 6)
                            .rotationEffect(.degrees(Double(i) * (360.0 / 7.0) + (idlePulse ? 8 : 0)))
                            .blur(radius: 0.5)
                    }
                }
                
                // Border ring
                Circle()
                    .stroke(
                        neuronColor.opacity(0.8),
                        lineWidth: isSelected ? 3 : 2
                    )
                    .frame(width: neuronRadius * 2, height: neuronRadius * 2)
                
                // Inner highlight (nucleus)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(neuron.isFiring ? 0.7 : 0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: neuronRadius * 0.6
                        )
                    )
                    .frame(width: neuronRadius * 1.2, height: neuronRadius * 1.2)
                
                // Selection ring
                if isSelected {
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                        .frame(width: neuronRadius * 2.6, height: neuronRadius * 2.6)
                }
                
                // Connection source indicator (dashed ring)
                if isConnectionSource {
                    Circle()
                        .stroke(
                            Color.orange.opacity(0.8),
                            style: StrokeStyle(lineWidth: 2, dash: [4, 4])
                        )
                        .frame(width: neuronRadius * 2.8, height: neuronRadius * 2.8)
                }
                
                // "Tap me" pulse for connection targets
                if isConnectingMode && !isConnectionSource {
                    Circle()
                        .stroke(AppColor.accentGreen.opacity(0.4), lineWidth: 1.5)
                        .frame(width: neuronRadius * 3.2, height: neuronRadius * 3.2)
                        .scaleEffect(pulsePhase ? 1.15 : 1.0)
                        .opacity(pulsePhase ? 0.3 : 0.7)
                        .onAppear { pulsePhase = true }
                        .animation(
                            .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                            value: pulsePhase
                        )
                }
                
                // Charge indicator ring (electric arc)
                if neuron.currentCharge > 0 {
                    Circle()
                        .trim(from: 0, to: neuron.chargeRatio)
                        .stroke(
                            glowColor,
                            style: StrokeStyle(
                                lineWidth: 3,
                                lineCap: .round,
                                dash: idlePulse ? [4, 6] : [6, 4]
                            )
                        )
                        .frame(width: neuronRadius * 2.3, height: neuronRadius * 2.3)
                        .rotationEffect(.degrees(-90))
                        .shadow(color: glowColor, radius: 4)
                        .scaleEffect(neuron.isFiring ? 1.2 : 1.0)
                        .opacity(neuron.isFiring ? 0 : 1)
                }
                
                // Particle burst on firing
                if showParticles {
                    ForEach(0..<particleCount, id: \.self) { i in
                        let angle = (Double(i) / Double(particleCount)) * 2.0 * .pi
                        let distance: CGFloat = particlePhase * 45
                        let size: CGFloat = CGFloat(3 + (i % 3)) // Varying sizes
                        Circle()
                            .fill(glowColor.opacity(1.0 - particlePhase))
                            .frame(width: size, height: size)
                            .offset(
                                x: cos(angle) * distance,
                                y: sin(angle) * distance
                            )
                            .blur(radius: 1)
                    }
                }
                
                // Biological Labels (shown when zoomed in)
                if isImmersionMode && canvasScale > 1.2 {
                    VStack {
                        Spacer()
                        Text("Soma")
                            .font(.system(size: 10 / canvasScale, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.horizontal, 6 / canvasScale)
                            .padding(.vertical, 2 / canvasScale)
                            .background(Capsule().fill(Color.black.opacity(0.5)))
                            .offset(y: (neuronRadius * 2) + 15)
                    }
                    .allowsHitTesting(false)
                    
                    if neuron.isFiring {
                        VStack {
                            Text("Action Potential")
                                .font(.system(size: 9 / canvasScale, weight: .bold, design: .rounded))
                                .foregroundStyle(AppColor.accentGreen)
                                .padding(.horizontal, 6 / canvasScale)
                                .padding(.vertical, 2 / canvasScale)
                                .background(Capsule().fill(Color.black.opacity(0.6)))
                                .offset(y: -(neuronRadius * 2) - 15)
                            Spacer()
                        }
                        .allowsHitTesting(false)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .scaleEffect(neuron.isFiring ? 1.15 : (isDragging ? 1.1 : 1.0))
            .shadow(
                color: glowColor.opacity(neuron.isFiring ? 0.8 : (isDragging ? 0.5 : 0.3)),
                radius: neuron.isFiring ? 20 : (isDragging ? 14 : 8)
            )
            .offset(y: (idlePulse && !isDragging) ? -3 : 3)
            .position(neuron.position)
            .highPriorityGesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        if !isConnectingMode {
                            isDragging = true
                            onDrag(value.location)
                        }
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
            .onLongPressGesture(minimumDuration: 0.5) {
                onLongPress()
            }
            .onTapGesture {
                onTap()
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: neuron.isFiring)
            .animation(.easeInOut(duration: 0.25), value: neuron.currentCharge)
            .animation(.easeInOut(duration: 0.2), value: isDragging)
            .animation(.easeInOut(duration: 0.3), value: neuron.isCoolingDown)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: idlePulse)
            .onAppear {
                idlePulse = true
            }
            .onChange(of: neuron.isFiring) { oldValue, newValue in
                if newValue && !oldValue {
                    emitParticles()
                }
            }
            .accessibilityLabel(neuron.accessibilityDescription)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(isConnectingMode ? "Tap to connect" : "Tap to fire this neuron")
        }
    }
    
    // MARK: - Particle Emission
    
    private func emitParticles() {
        showParticles = true
        particlePhase = 0
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            particlePhase = 1.0
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            showParticles = false
            particlePhase = 0
        }
    }
    
    // MARK: - Computed Colors
    
    private var chargeColor: Color {
        let ratio = neuron.chargeRatio
        return Color(
            red: 1.0 * ratio,
            green: 0.8 * ratio,
            blue: 0.2 * ratio
        )
    }
    
    private var neuronColor: Color {
        if neuron.isFiring {
            return Color(hue: neuron.colorHue, saturation: 0.2, brightness: 1.0)
        } else if neuron.isCoolingDown {
            return Color(hue: neuron.colorHue, saturation: 0.4, brightness: 0.45) // Dimmed during cooldown
        } else if neuron.currentCharge > 0 {
            let ratio = neuron.chargeRatio
            return Color(
                hue: fmod(neuron.colorHue + ratio * 0.1, 1.0), // shift hue slightly as it charges
                saturation: 0.7 - ratio * 0.2,
                brightness: 0.9 + ratio * 0.1
            )
        } else {
            return Color(hue: neuron.colorHue, saturation: 0.7, brightness: 0.9)
        }
    }
    
    private var glowColor: Color {
        if neuron.isFiring {
            return Color(hue: neuron.colorHue, saturation: 0.4, brightness: 1.0)
        } else if neuron.currentCharge > 0 {
            return Color.yellow
        } else {
            return Color(hue: neuron.colorHue, saturation: 0.9, brightness: 1.0)
        }
    }
}
