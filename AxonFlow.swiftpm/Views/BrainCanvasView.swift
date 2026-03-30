import TipKit
import SwiftUI

@available(iOS 17.0, *)
struct BrainCanvasView: View {
    @State private var viewModel = BrainViewModel()
    @State private var showContextualHelp = false
    
    @AppStorage("hasSeenCanvasWalkthrough") private var hasSeenCanvasWalkthrough = false
    @StateObject private var walkthrough = CanvasWalkthroughManager()
    
    // Help popover states
    @State private var showExcitatoryHelp = false
    @State private var showInhibitoryHelp = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                AnimatedGradientBackground()
                
                // Actionable canvas area (Zoomable)
                ZoomableCanvasView(viewModel: viewModel) {
                    ZStack {
                        // Canvas (synapses + neurons)
                        canvasContent(in: geometry)
                        
                        // Connecting line preview
                        if viewModel.isConnecting,
                           let fromID = viewModel.connectingFromID,
                           let fromNeuron = viewModel.network.neuron(withID: fromID),
                           let endPoint = viewModel.connectingLineEnd {
                            SynapsePath(from: fromNeuron.position, to: endPoint)
                                .stroke(
                                    Color.orange.opacity(0.5),
                                    style: StrokeStyle(
                                        lineWidth: 2,
                                        lineCap: .round,
                                        dash: [8, 6]
                                    )
                                )
                                .allowsHitTesting(false)
                        }
                    }
                }
                // Removed AddNeuronTip popover as it conflicts with walkthrough
                
                // Synapse type chooser popover
                if viewModel.showSynapseTypeChooser {
                    synapseTypeChooser
                }
                
                // Remove Item Popover
                if viewModel.showRemoveMenu {
                    removeMenu
                }
                
                // Top Center Banners (Challenge & Connection)
                VStack(spacing: 12) {
                    if let challenge = viewModel.currentChallenge, !viewModel.challengeCompleted {
                        challengeBanner(challenge)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    if viewModel.isConnecting {
                        connectionBanner
                            .allowsHitTesting(false)
                            .transition(.scale.combined(with: .opacity))
                    }
                    Spacer()
                }
                .padding(.top, 50)
                .zIndex(50)
                
                // Top Overlays (Neuron Count & Metrics)
                VStack {
                    HStack(alignment: .top) {
                        neuronCounter
                        Spacer()
                        MetricsPanelView(viewModel: viewModel)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    Spacer()
                }
                
                // Preset explanation toast
                if viewModel.showPresetExplanation {
                    VStack {
                        Spacer()
                        presetExplanationBanner
                        Spacer().frame(height: 120)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.horizontal, 40)
                }
                
                // Control panel
                VStack {
                    Spacer()
                    ControlPanelView(viewModel: viewModel)
                        .environmentObject(walkthrough)
                        .padding(.bottom, 20)
                }
                
                // Learning overlay
                if viewModel.isLearningMode {
                    LearningOverlayView(isPresented: $viewModel.isLearningMode)
                }
                
                // Success overlay
                if viewModel.showChallengeSuccess, let challenge = viewModel.currentChallenge {
                    SuccessOverlayView(challenge: challenge) {
                        viewModel.dismissChallenge()
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    .zIndex(200)
                }
                
                // Synapse Education Modal
                if viewModel.showSynapseEducationModal {
                    SynapseEducationModal(viewModel: viewModel)
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                        .zIndex(100)
                }
                
                // Bio Mode Tip Modal
                if viewModel.showBioModeTipModal {
                    BioModeTipModal(viewModel: viewModel)
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                        .zIndex(100)
                }
                
                // Contextual Help Overlay
                // Removed Contextual Help Button as requested
                
                // Walkthrough Intro
                if walkthrough.showIntro {
                    WalkthroughIntroView(walkthrough: walkthrough)
                }
            }
            .overlayPreferenceValue(ButtonFramePreferenceKey.self) { preferences in
                if walkthrough.showTooltip {
                    WalkthroughTooltipView(walkthrough: walkthrough, preferences: preferences)
                }
            }
            .onAppear {
                if !hasSeenCanvasWalkthrough {
                    // Slight delay ensures layout geometry is ready
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        walkthrough.start()
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.showChallengeList) {
            ChallengeListView(viewModel: viewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $viewModel.showPresetList) {
            PresetListView(viewModel: viewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Canvas Content
    
    private func canvasContent(in geometry: GeometryProxy) -> some View {
        ZStack {
            // Tap-to-add on empty space (only when NOT connecting)
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { location in
                    handleCanvasTap(at: location)
                }
            
            // Synapses layer
            ForEach(viewModel.network.synapses) { synapse in
                if let fromNeuron = viewModel.network.neuron(withID: synapse.fromNeuronID),
                   let toNeuron = viewModel.network.neuron(withID: synapse.toNeuronID) {
                    SynapseView(
                        synapse: synapse,
                        fromPosition: fromNeuron.position,
                        toPosition: toNeuron.position,
                        isSelected: viewModel.selectedSynapseID == synapse.id,
                        isImmersionMode: viewModel.isImmersionMode,
                        canvasScale: viewModel.canvasScale,
                        onTap: {
                            viewModel.selectSynapse(synapse.id)
                        },
                        onLongPress: {
                            let midPoint = CGPoint(
                                x: (fromNeuron.position.x + toNeuron.position.x) / 2,
                                y: (fromNeuron.position.y + toNeuron.position.y) / 2
                            )
                            viewModel.showRemoveMenu(for: synapse.id, isNeuron: false, at: midPoint)
                        }
                    )
                }
            }
            
            // Neurons layer
            ForEach(viewModel.network.neurons) { neuron in
                NeuronView(
                    neuron: neuron,
                    isSelected: viewModel.selectedNeuronID == neuron.id,
                    isConnectionSource: viewModel.connectingFromID == neuron.id,
                    isConnectingMode: viewModel.isConnecting,
                    isImmersionMode: viewModel.isImmersionMode,
                    canvasScale: viewModel.canvasScale,
                    onTap: {
                        handleNeuronTap(neuron)
                    },
                    onDrag: { point in
                        viewModel.moveNeuron(neuron.id, to: point)
                    },
                    onLongPress: {
                        viewModel.showRemoveMenu(for: neuron.id, isNeuron: true, at: neuron.position)
                    }
                )
            }
        }
    }
    
    // MARK: - Gesture Handling
    
    private func handleCanvasTap(at location: CGPoint) {
        if viewModel.showRemoveMenu {
            viewModel.dismissRemoveMenu()
        } else if viewModel.showSynapseTypeChooser {
            viewModel.dismissSynapseTypeChooser()
        } else if viewModel.isConnecting {
            viewModel.cancelConnecting()
        } else {
            if viewModel.neuronAt(location) == nil {
                if viewModel.selectedNeuronID != nil {
                    viewModel.selectNeuron(nil)
                } else {
                    viewModel.addNeuron(at: location)
                }
            }
        }
    }
    
    private func handleNeuronTap(_ neuron: Neuron) {
        if viewModel.showRemoveMenu {
            viewModel.dismissRemoveMenu()
            return
        }
        
        if viewModel.showSynapseTypeChooser {
            // Dismiss if tapping elsewhere while chooser is shown
            viewModel.dismissSynapseTypeChooser()
            return
        }
        
        if viewModel.isConnecting {
            if viewModel.connectingFromID == nil {
                viewModel.startConnecting(from: neuron.id)
            } else if viewModel.connectingFromID == neuron.id {
                viewModel.cancelConnecting()
            } else {
                viewModel.finishConnecting(to: neuron.id)
            }
        } else {
            viewModel.selectNeuron(neuron.id)
            viewModel.fireNeuron(neuron.id)
        }
    }
    
    // MARK: - Synapse Type Chooser
    
    private var synapseTypeChooser: some View {
        VStack(spacing: 8) {
            Text("Connection Type")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
            
            HStack(spacing: 12) {
                // Excitatory Button Group
                HStack(spacing: 0) {
                    Button {
                        viewModel.confirmConnection(type: .excitatory)
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(AppColor.excitatory)
                                .frame(width: 8, height: 8)
                            Text("Excitatory")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(.white)
                        .padding(.leading, 16)
                        .padding(.trailing, 8)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        showExcitatoryHelp.toggle()
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.trailing, 12)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showExcitatoryHelp, attachmentAnchor: .point(.top), arrowEdge: .bottom) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Excitatory Synapse")
                                .font(.headline)
                                .foregroundStyle(AppColor.excitatory)
                            Text("Increases the charge (voltage) of the receiving neuron. If it receives enough excitatory signals, it will fire an action potential.")
                                .font(.subheadline)
                        }
                        .padding()
                        .frame(width: 250)
                        .presentationCompactAdaptation(.popover)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppColor.excitatory.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(AppColor.excitatory.opacity(0.4), lineWidth: 1)
                        )
                )
                
                // Inhibitory Button Group
                HStack(spacing: 0) {
                    Button {
                        viewModel.confirmConnection(type: .inhibitory)
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(AppColor.inhibitory)
                                .frame(width: 8, height: 8)
                            Text("Inhibitory")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(.white)
                        .padding(.leading, 16)
                        .padding(.trailing, 8)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        showInhibitoryHelp.toggle()
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.trailing, 12)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showInhibitoryHelp, attachmentAnchor: .point(.top), arrowEdge: .bottom) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Inhibitory Synapse")
                                .font(.headline)
                                .foregroundStyle(AppColor.inhibitory)
                            Text("Decreases the charge of the receiving neuron, making it harder or impossible for it to fire an action potential.")
                                .font(.subheadline)
                        }
                        .padding()
                        .frame(width: 250)
                        .presentationCompactAdaptation(.popover)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppColor.inhibitory.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(AppColor.inhibitory.opacity(0.4), lineWidth: 1)
                        )
                )
                .popoverTip(InhibitorySynapseTip(), arrowEdge: .bottom)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.4), radius: 20, y: 5)
        .position(
            x: viewModel.synapseTypeChooserPosition.x,
            y: viewModel.synapseTypeChooserPosition.y - 80
        )
        .transition(.scale.combined(with: .opacity))
    }
    
    // MARK: - Remove Menu
    
    private var removeMenu: some View {
        Button(role: .destructive) {
            viewModel.confirmRemoveSelectedItem()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 14, weight: .bold))
                Text("Remove")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(Color.red.opacity(0.8))
                    .shadow(color: Color.red.opacity(0.4), radius: 8, y: 4)
            )
        }
        .buttonStyle(.plain)
        .position(
            x: viewModel.removeMenuPosition.x,
            y: viewModel.removeMenuPosition.y - 60
        )
        .transition(.scale.combined(with: .opacity))
        .zIndex(50)
    }
    
    // MARK: - UI Components
    
    private var connectionBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "link")
                .font(.system(size: 14, weight: .semibold))
            
            if viewModel.connectingFromID == nil {
                Text("Tap the first neuron")
            } else {
                Text("Tap a second neuron to connect")
            }
        }
        .font(.system(size: 14, weight: .medium, design: .rounded))
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color.orange.opacity(0.25))
                .overlay(
                    Capsule()
                        .strokeBorder(Color.orange.opacity(0.4), lineWidth: 1)
                )
        )
        .transition(.scale.combined(with: .opacity))
    }
    
    private func challengeBanner(_ challenge: Challenge) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color(red: 1.0, green: 0.8, blue: 0.2))
            
            Text(challenge.title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
            
            Spacer().frame(width: 8)
            
            Button {
                viewModel.dismissChallenge()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(6)
                    .background(Circle().fill(.white.opacity(0.1)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.15))
                .overlay(
                    Capsule()
                        .strokeBorder(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.3), lineWidth: 1)
                )
        )
        .transition(.scale.combined(with: .opacity))
    }
    
    private var neuronCounter: some View {
        HStack(spacing: 6) {
            Image(systemName: "circle.circle")
                .font(.system(size: 12, weight: .medium))
            
            Text("\(viewModel.network.neurons.count) / \(BrainViewModel.maxNeurons)")
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
        }
        .foregroundStyle(.white.opacity(0.5))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
    }
    
    private var presetExplanationBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 18))
                .foregroundStyle(Color(red: 1.0, green: 0.8, blue: 0.2))
            
            Text(viewModel.presetExplanation)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
                .lineSpacing(2)
            
            Spacer().frame(width: 4)
            
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    viewModel.showPresetExplanation = false
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(6)
                    .background(Circle().fill(.white.opacity(0.1)))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 15, y: 5)
    }
}

@available(iOS 17.0, *)
struct ZoomableCanvasView<Content: View>: View {
    @Bindable var viewModel: BrainViewModel
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        content()
            .scaleEffect(viewModel.canvasScale)
            .offset(viewModel.canvasOffset)
            // .drawingGroup() // Only if performance requires it, currently keeping it lightweight
            .gesture(
                SimultaneousGesture(
                    MagnificationGesture()
                        .onChanged { value in
                            let newScale = viewModel.lastScale * value
                            viewModel.canvasScale = min(max(newScale, 0.5), 2.5)
                        }
                        .onEnded { _ in
                            viewModel.lastScale = viewModel.canvasScale
                        },
                    DragGesture()
                        .onChanged { value in
                            viewModel.canvasOffset = CGSize(
                                width: viewModel.lastOffset.width + value.translation.width,
                                height: viewModel.lastOffset.height + value.translation.height
                            )
                        }
                        .onEnded { _ in
                            viewModel.lastOffset = viewModel.canvasOffset
                        }
                )
            )
            .onTapGesture(count: 2) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    viewModel.canvasScale = 1.0
                    viewModel.canvasOffset = .zero
                    viewModel.lastScale = 1.0
                    viewModel.lastOffset = .zero
                }
            }
    }
}

// MARK: - Metrics Panel

@available(iOS 17.0, *)
struct MetricsPanelView: View {
    @Bindable var viewModel: BrainViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 10) {
                Image(systemName: "cpu")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color(white: 0.9))
                Text("Brain State")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.bottom, 6)
            
            // 1. Brain Activity
            let activePathways = viewModel.network.synapses.filter { $0.isActive }.count
            let activityStatus = activePathways == 0 ? "Calm" : (activePathways < 4 ? "Active" : "Highly Active")
            let activityColor = activePathways == 0 ? Color.gray : (activePathways < 4 ? AppColor.neuronCyan : AppColor.accentGreen)
            
            MetricRow(icon: "bolt.fill", title: "Activity", value: activityStatus, color: activityColor)
            
            // 2. Learning Strength
            let excitatory = viewModel.network.synapses.filter { $0.type == .excitatory }
            let plasticityScore = excitatory.reduce(0) { $0 + $1.activationCount }
            let learningStatus = plasticityScore < 5 ? "Weak" : (plasticityScore < 15 ? "Growing" : "Strong")
            let learningColor = plasticityScore < 5 ? AppColor.accentOrange : (plasticityScore < 15 ? AppColor.neuronCyan : AppColor.accentGreen)
            
            MetricRow(icon: "brain.head.profile", title: "Learning", value: learningStatus, color: learningColor)
            
            // 3. Reaction Speed
            let avgDelay = excitatory.isEmpty ? 0.3 : excitatory.reduce(0) { $0 + $1.transmissionDelay } / Double(excitatory.count)
            let speedStatus = excitatory.isEmpty ? "Idle" : (avgDelay > 0.25 ? "Slow" : (avgDelay > 0.15 ? "Moderate" : "Fast"))
            let speedColor = excitatory.isEmpty ? Color.gray : (avgDelay > 0.25 ? AppColor.accentOrange : (avgDelay > 0.15 ? AppColor.neuronCyan : AppColor.accentGreen))
            
            MetricRow(icon: "stopwatch.fill", title: "Reaction", value: speedStatus, color: speedColor)
        }
        .frame(width: 250)
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.35), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
        )
        .shadow(color: .black.opacity(0.5), radius: 25, y: 12)
    }
}

struct MetricRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.25))
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(color)
            }
            .shadow(color: color.opacity(0.5), radius: 6)
            
            Text(title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
            
            Spacer(minLength: 6)
            
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}
