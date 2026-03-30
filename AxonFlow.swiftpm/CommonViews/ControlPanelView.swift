import TipKit
import SwiftUI

@available(iOS 17.0, *)
struct ControlPanelView: View {
    @Bindable var viewModel: BrainViewModel
    @EnvironmentObject var walkthrough: CanvasWalkthroughManager
    
    var body: some View {
        VStack(spacing: 0) {
            // Status message
            if !viewModel.statusMessage.isEmpty {
                Text(viewModel.statusMessage)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                    )
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Main control panel
            HStack(spacing: 6) {
                // Reset button
                controlButton(
                    icon: "arrow.counterclockwise",
                    label: "Reset",
                    color: Color(red: 1.0, green: 0.4, blue: 0.4),
                    buttonType: .reset
                ) {
                    viewModel.resetNetwork()
                }
                
                controlDivider
                
                // Add Neuron button
                controlButton(
                    icon: "plus.circle.fill",
                    label: "Add",
                    color: Color(red: 0.3, green: 0.8, blue: 1.0),
                    buttonType: .add
                ) {
                    let x = CGFloat.random(in: 100...700)
                    let y = CGFloat.random(in: 150...600)
                    viewModel.addNeuron(at: CGPoint(x: x, y: y))
                }
                
                controlDivider
                
                // Connect button
                controlButton(
                    icon: viewModel.isConnecting ? "link.circle.fill" : "link.circle",
                    label: viewModel.isConnecting ? "Cancel" : "Connect",
                    color: Color(red: 1.0, green: 0.7, blue: 0.2),
                    isActive: viewModel.isConnecting,
                    buttonType: .connect
                ) {
                    if viewModel.isConnecting {
                        viewModel.cancelConnecting()
                    } else {
                        viewModel.enterConnectMode()
                    }
                }
                .popoverTip(ConnectNeuronsTip(), arrowEdge: .bottom)
                
                controlDivider
                
                // Challenges button
                controlButton(
                    icon: "trophy.fill",
                    label: "Challenges",
                    color: Color(red: 1.0, green: 0.8, blue: 0.2),
                    buttonType: .challenges
                ) {
                    viewModel.showChallengeList = true
                }
                
                controlDivider
                
                // Examples button
                controlButton(
                    icon: "square.grid.2x2.fill",
                    label: "Examples",
                    color: Color(red: 0.3, green: 0.9, blue: 0.6),
                    buttonType: .examples
                ) {
                    viewModel.showPresetList = true
                }
                
                controlDivider
                
                // Bio Mode button group
                HStack(spacing: 0) {
                    controlButton(
                        icon: viewModel.isImmersionMode ? "leaf.fill" : "leaf",
                        label: "Bio View",
                        color: Color(red: 0.4, green: 0.9, blue: 0.4),
                        isActive: viewModel.isImmersionMode,
                        buttonType: .bioView
                    ) {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            viewModel.isImmersionMode.toggle()
                            if viewModel.isImmersionMode && !viewModel.hasSeenBioModeTip {
                                viewModel.hasSeenBioModeTip = true
                                viewModel.showBioModeTipModal = true
                            }
                        }
                    }
                    
                    Button(action: {
                        if walkthrough.showTooltip { return }
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            viewModel.showBioModeTipModal = true
                        }
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(width: 24, height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .offset(x: -8, y: -16) // Position near top right of button area
                }
                
                // Learn Pattern button
                controlButton(
                    icon: "brain.head.profile.fill",
                    label: "Learn",
                    color: Color(red: 0.8, green: 0.3, blue: 0.8),
                    buttonType: .learn
                ) {
                    viewModel.isLearningMode = true
                }
                
                controlDivider
                
                // Sleep (Consolidate) button
                controlButton(
                    icon: "moon.stars.fill",
                    label: "Sleep",
                    color: Color(red: 0.2, green: 0.4, blue: 0.9),
                    buttonType: .sleep
                ) {
                    viewModel.triggerSleepConsolidation()
                }
                
                // Delete + Threshold (when a neuron is selected and not connecting, or walkthrough is active)
                if walkthrough.showTooltip || (viewModel.selectedNeuronID != nil && !viewModel.isConnecting) {
                    controlDivider
                    
                    // Delete button
                    controlButton(
                        icon: "trash.fill",
                        label: "Delete",
                        color: Color(red: 1.0, green: 0.3, blue: 0.3),
                        buttonType: .delete
                    ) {
                        if let selectedID = viewModel.selectedNeuronID {
                            viewModel.removeNeuron(selectedID)
                        }
                    }
                    
                    VStack(spacing: 2) {
                        Text("Threshold")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.6))
                        
                        HStack(spacing: 8) {
                            Slider(
                                value: Binding(
                                    get: { viewModel.selectedNeuronThreshold },
                                    set: { newValue in
                                        if !walkthrough.showTooltip {
                                            viewModel.updateThreshold(newValue)
                                        }
                                    }
                                ),
                                in: 0.5...3.0,
                                step: 0.1
                            )
                            .tint(Color(red: 0.3, green: 0.8, blue: 1.0))
                            .frame(width: 100)
                            .allowsHitTesting(!walkthrough.showTooltip) // ignore drag during walkthrough
                            
                            Text(String(format: "%.1f", viewModel.selectedNeuronThreshold))
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(width: 30)
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    .scaleEffect(walkthrough.showTooltip && walkthrough.currentStep == ButtonType.threshold.rawValue ? 1.1 : 1.0)
                    .shadow(color: walkthrough.showTooltip && walkthrough.currentStep == ButtonType.threshold.rawValue ? Color.white.opacity(0.5) : .clear, radius: walkthrough.showTooltip && walkthrough.currentStep == ButtonType.threshold.rawValue ? 10 : 0)
                    .anchorPreference(
                        key: ButtonFramePreferenceKey.self,
                        value: .bounds,
                        transform: { [.threshold: $0] }
                    )
                }
                // Delete connection (when a synapse is selected)
                if let selectedSynapseID = viewModel.selectedSynapseID, !walkthrough.showTooltip {
                    controlDivider
                    
                    controlButton(
                        icon: "scissors",
                        label: "Cut Link",
                        color: Color(red: 1.0, green: 0.5, blue: 0.2)
                    ) {
                        viewModel.removeSynapse(selectedSynapseID)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            } // End of HStack
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.2),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1.0
                            )
                    )
            )
            .shadow(color: .black.opacity(0.3), radius: 25, y: 8)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModel.statusMessage.isEmpty)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModel.selectedNeuronID)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModel.isConnecting)
    }
    
    private var controlDivider: some View {
        Divider()
            .frame(height: 40)
            .overlay(Color.white.opacity(0.2))
    }
    
    private func controlButton(
        icon: String,
        label: String,
        color: Color,
        isActive: Bool = false,
        buttonType: ButtonType? = nil,
        action: @escaping () -> Void
    ) -> some View {
        let isWalkthroughActive = walkthrough.showTooltip && walkthrough.currentStep == buttonType?.rawValue
        
        return Button(action: {
            if walkthrough.showTooltip { return }
            action()
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(isActive ? color : .white.opacity(0.95))
                    .frame(width: 42, height: 42)
                    .background(
                        Circle()
                            .fill(color.opacity(isActive ? 0.35 : 0.15))
                            .shadow(color: isActive ? color.opacity(0.6) : .clear, radius: 8)
                    )
                
                Text(label)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isWalkthroughActive ? 1.1 : 1.0)
        .shadow(color: isWalkthroughActive ? Color.white.opacity(0.5) : .clear, radius: isWalkthroughActive ? 10 : 0)
        .anchorPreference(
            key: ButtonFramePreferenceKey.self,
            value: .bounds,
            transform: { buttonType != nil ? [buttonType!: $0] : [:] }
        )
    }
}
