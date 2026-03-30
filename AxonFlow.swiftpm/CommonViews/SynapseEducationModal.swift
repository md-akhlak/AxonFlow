import SwiftUI

@available(iOS 17.0, *)
struct SynapseEducationModal: View {
    @Bindable var viewModel: BrainViewModel
    
    @State private var animateSignal = false
    @State private var animateVesicles = false
    
    var body: some View {
        ZStack {
            // Backdrop
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }
            
            // Modal content
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("🧬 Synapse Created")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Button(action: dismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
                
                // Animation Area
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.3))
                        .frame(height: 120)
                    
                    HStack(spacing: 40) {
                        // Neuron A
                        ZStack {
                            Circle()
                                .fill(AppColor.neuronCyan.opacity(0.3))
                                .frame(width: 40, height: 40)
                                .shadow(color: AppColor.neuronCyan, radius: animateSignal ? 10 : 0)
                            
                            Circle()
                                .fill(AppColor.neuronCyan)
                                .frame(width: 24, height: 24)
                        }
                        
                        // Synapse Gap
                        ZStack {
                            Rectangle()
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 3)
                            
                            // Signal
                            Circle()
                                .fill(Color.white)
                                .frame(width: 8, height: 8)
                                .offset(x: animateSignal ? 80 : -80)
                                .opacity(animateSignal ? 1 : 0)
                            
                            // Vesicles
                            if animateVesicles {
                                ForEach(0..<5) { i in
                                    Circle()
                                        .fill(AppColor.excitatory)
                                        .frame(width: 4, height: 4)
                                        .offset(x: CGFloat.random(in: -10...10), y: CGFloat.random(in: -10...10))
                                        .animation(.easeOut(duration: 0.5).delay(Double(i) * 0.1), value: animateVesicles)
                                }
                            }
                        }
                        .frame(width: 100)
                        
                        // Neuron B
                        ZStack {
                            Circle()
                                .fill(AppColor.neuronCyan.opacity(0.3))
                                .frame(width: 40, height: 40)
                                .shadow(color: AppColor.neuronCyan, radius: animateSignal ? 0 : 10)
                            
                            Circle()
                                .fill(AppColor.neuronCyan)
                                .frame(width: 24, height: 24)
                        }
                    }
                }
                
                // Explanation
                VStack(alignment: .leading, spacing: 12) {
                    Text("A synapse is the connection between two neurons.")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Text("When the first neuron fires, it sends an electrical signal down its axon. At the synapse, chemical messengers carry the signal to the next neuron.")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Text("Stronger synapses transmit signals faster and more reliably.")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(AppColor.accentGreen)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Expandable Info
                DisclosureGroup(
                    content: {
                        VStack(alignment: .leading, spacing: 10) {
                            bulletPoint(text: "Repeated firing strengthens the synapse.")
                            bulletPoint(text: "Stronger synapses lower reaction time.")
                            bulletPoint(text: "Unused synapses weaken over time.")
                        }
                        .padding(.top, 8)
                        .padding(.leading, 12)
                    },
                    label: {
                        Text("How Learning Changes This")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                )
                .tint(AppColor.neuronCyan)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
                
                // Buttons
                HStack(spacing: 16) {
                    Button(action: {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            viewModel.isLearningMode = true
                        }
                    }) {
                        Text("Learn More")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: dismiss) {
                        Text("Got it")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(AppColor.neuronCyan)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .frame(maxWidth: 400)
            .shadow(color: .black.opacity(0.5), radius: 30, y: 15)
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func bulletPoint(text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(AppColor.neuronCyan)
                .frame(width: 6, height: 6)
                .padding(.top, 6)
            
            Text(text)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
        }
    }
    
    private func startAnimation() {
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            Task { @MainActor in
                animateSignal = false
                animateVesicles = false
                
                withAnimation(.easeIn(duration: 0.4)) {
                    animateSignal = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation {
                        animateVesicles = true
                    }
                }
            }
        }
    }
    
    private func dismiss() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            viewModel.showSynapseEducationModal = false
        }
    }
}
