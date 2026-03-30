import SwiftUI

@available(iOS 17.0, *)
struct ContextualHelpModal: View {
    @Bindable var viewModel: BrainViewModel
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            // Backdrop
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }
            
            // Modal content
            VStack(spacing: 20) {
                // Header
                HStack {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.title)
                        .foregroundStyle(AppColor.neuronCyan)
                    
                    Text("What's happening?")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Button(action: dismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
                
                // Dynamic Content block
                VStack(alignment: .leading, spacing: 16) {
                    helpContent
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.3))
                )
                
                // Button
                Button(action: dismiss) {
                    Text("Got it")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(AppColor.neuronCyan)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
            .frame(maxWidth: 420)
            .shadow(color: .black.opacity(0.6), radius: 40, y: 20)
        }
    }
    
    @ViewBuilder
    private var helpContent: some View {
        if viewModel.isConnecting {
            helpRow(icon: "link", title: "Connecting Mode", text: "Tap a second neuron to form a synapse (connection) with the first one you tapped. Choose Excitatory (+) or Inhibitory (-).")
        } else if viewModel.isImmersionMode {
            helpRow(icon: "leaf.fill", title: "Biological View", text: "You're viewing accurate biological terminology. Zoom in to see the names of specific parts like the Soma, Axon, and Dendrites.")
        } else if viewModel.showSynapseTypeChooser {
            helpRow(icon: "bolt.fill", title: "Connection Type", text: "Choose how these neurons interact.\n• Excitatory: Passes signal forward.\n• Inhibitory: Stops the next neuron from firing.")
        } else if let challenge = viewModel.currentChallenge {
            helpRow(icon: "trophy.fill", title: "Challenge Mode", text: "You're trying to solve: \(challenge.title).\nExperiment with connections until you achieve the goal.")
        } else if viewModel.network.neurons.isEmpty {
            helpRow(icon: "plus.circle", title: "Empty Canvas", text: "Tap anywhere on the empty screen or press the Add button to create your first neuron.")
        } else if viewModel.network.synapses.isEmpty {
            helpRow(icon: "circle.circle", title: "Neurons Isolated", text: "You have neurons, but they aren't talking! Tap 'Connect' or tap a neuron twice, then tap another to link them.")
        } else {
            helpRow(icon: "brain", title: "Network Active", text: "Tap a neuron to make it fire an action potential. Watch how the signal travels across the network and changes the synaptic strength over time.")
        }
    }
    
    private func helpRow(icon: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 18) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(AppColor.accentGreen)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                
                Text(text)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)
            }
        }
    }
    
    private func dismiss() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isPresented = false
        }
    }
}
