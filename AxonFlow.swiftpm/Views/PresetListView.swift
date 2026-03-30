import SwiftUI

@available(iOS 17.0, *)
struct PresetListView: View {
    @Bindable var viewModel: BrainViewModel
    @Environment(\.dismiss) private var dismiss
    
    private let presets: [(name: String, icon: String, description: String, color: Color, action: String)] = [
        (
            "Reflex Arc",
            "bolt.horizontal.fill",
            "A simple sensory → interneuron → motor pathway. This is how reflexes work — signals travel from sensor to brain to muscle in milliseconds!",
            Color(red: 0.3, green: 0.8, blue: 1.0),
            "reflexArc"
        ),
        (
            "Chain Reaction",
            "link",
            "Five neurons in a line. Fire the first one and watch the signal cascade through the entire chain — just like a neural pathway!",
            Color(red: 1.0, green: 0.7, blue: 0.2),
            "chainReaction"
        ),
        (
            "Balanced Circuit",
            "scale.3d",
            "A circuit with both excitatory and inhibitory connections. The target neuron only fires when excitation overcomes inhibition.",
            Color(red: 0.6, green: 0.4, blue: 1.0),
            "balancedCircuit"
        ),
        (
            "Loop Network",
            "arrow.triangle.2.circlepath",
            "Signals cycle around a loop of neurons. This is similar to how working memory keeps information active!",
            Color(red: 0.3, green: 0.9, blue: 0.6),
            "loopNetwork"
        ),
        (
            "Feedback Loop",
            "arrow.circlepath",
            "A Negative Feedback Loop. The source excites parallel processors, which then excite the output. Once the output fires, it sends an inhibitory signal back to the source to suppress further firing.",
            Color(red: 0.9, green: 0.4, blue: 0.4),
            "feedbackLoop"
        ),
        (
            "Central Hub",
            "star.fill",
            "Multiple inputs converge on a single hub neuron with a high threshold. It must integrate signals from multiple sources before it fires.",
            Color(red: 1.0, green: 0.8, blue: 0.2),
            "centralHub"
        ),
        (
            "Inhibitory Gate",
            "lock.fill",
            "A primary signal flows from sensory to motor. But if the 'Gate' neuron fires, it inhibits the interneuron, effectively blocking the main signal.",
            Color(red: 0.5, green: 0.5, blue: 0.6),
            "inhibitoryGate"
        ),
        (
            "Parallel Processing",
            "square.split.2x1.fill",
            "The same signal is split and processed simultaneously across two different pathways before converging back together.",
            Color(red: 0.2, green: 0.7, blue: 0.9),
            "parallelProcessing"
        ),
        (
            "Oscillator Circuit",
            "waveform",
            "A Half-Center Oscillator producing rhythmic activity. When one side fires, it excites output while inhibiting the other side.",
            Color(red: 0.8, green: 0.3, blue: 0.8),
            "oscillatorCircuit"
        )
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.02, green: 0.02, blue: 0.08),
                        Color(red: 0.05, green: 0.02, blue: 0.15)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Load a pre-built neural circuit to explore how different network structures work!")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        
                        ForEach(presets, id: \.name) { preset in
                            presetCard(preset)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Example Networks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func presetCard(_ preset: (name: String, icon: String, description: String, color: Color, action: String)) -> some View {
        Button {
            loadPreset(preset.action)
            dismiss()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(preset.color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: preset.icon)
                        .font(.system(size: 22))
                        .foregroundStyle(preset.color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(preset.name)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Text(preset.description)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                preset.color.opacity(0.2),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private func loadPreset(_ action: String) {
        switch action {
        case "reflexArc": viewModel.loadReflexArc()
        case "chainReaction": viewModel.loadChainReaction()
        case "balancedCircuit": viewModel.loadBalancedCircuit()
        case "loopNetwork": viewModel.loadLoopNetwork()
        case "feedbackLoop": viewModel.loadFeedbackLoop()
        case "centralHub": viewModel.loadCentralHub()
        case "inhibitoryGate": viewModel.loadInhibitoryGate()
        case "parallelProcessing": viewModel.loadParallelProcessing()
        case "oscillatorCircuit": viewModel.loadOscillatorCircuit()
        default: break
        }
    }
}
