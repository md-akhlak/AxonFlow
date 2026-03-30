import SwiftUI

// MARK: - Status Message Type

/// Categorized status messages for icon matching in the control panel
enum StatusType: Sendable {
    case info
    case success
    case warning
    
    var icon: String {
        switch self {
        case .info: return "info.circle.fill"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .info: return AppColor.neuronCyan
        case .success: return AppColor.accentGreen
        case .warning: return AppColor.accentOrange
        }
    }
}

@available(iOS 17.0, *)
@MainActor
@Observable
final class BrainViewModel {
    
    // MARK: - State
    var network = BrainNetwork()
    var selectedNeuronID: UUID?
    var selectedSynapseID: UUID?
    var isConnecting: Bool = false
    var connectingFromID: UUID?
    var connectingLineEnd: CGPoint?
    var isLearningMode: Bool = false
    var isImmersionMode: Bool = false // Phase 5
    var statusMessage: String = ""
    var statusType: StatusType = .info
    
    // Educational Modals
    var hasSeenSynapseTip: Bool {
        get { UserDefaults.standard.bool(forKey: "hasSeenSynapseTip") }
        set { UserDefaults.standard.set(newValue, forKey: "hasSeenSynapseTip") }
    }
    
    var hasSeenBioModeTip: Bool {
        get { UserDefaults.standard.bool(forKey: "hasSeenBioModeTip") }
        set { UserDefaults.standard.set(newValue, forKey: "hasSeenBioModeTip") }
    }
    
    var showSynapseEducationModal: Bool = false
    var showBioModeTipModal: Bool = false
    
    // Zoom + Pan State
    var canvasScale: CGFloat = 1.0
    var canvasOffset: CGSize = .zero
    var lastScale: CGFloat = 1.0
    var lastOffset: CGSize = .zero
    
    // Challenge state
    var currentChallenge: Challenge?
    var challengeCompleted: Bool = false
    var showChallengeList: Bool = false
    var showChallengeSuccess: Bool = false
    var activationSequence: [UUID] = []
    var completedChallengeIDs: Set<UUID> = []
    
    // Preset state
    var showPresetList: Bool = false
    var presetExplanation: String = ""
    var showPresetExplanation: Bool = false
    
    // Synapse type chooser
    var pendingConnectionTarget: UUID?
    var showSynapseTypeChooser: Bool = false
    var synapseTypeChooserPosition: CGPoint = .zero
    
    // Remove Menu State
    var showRemoveMenu: Bool = false
    var removeMenuPosition: CGPoint = .zero
    var itemToRemove: (id: UUID, isNeuron: Bool)?
    
    // Task tracking for cleanup
    private var activeTasks: [Task<Void, Never>] = []
    private var engineTask: Task<Void, Never>?
    
    static let maxNeurons = 20
    
    init() {
        startEngine()
    }
    

    
    // MARK: - Engine Loop
    private func startEngine() {
        engineTask?.cancel()
        engineTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(16))
                guard let self, !Task.isCancelled else { return }
                self.engineTick()
            }
        }
    }
    
    private func engineTick() {
        let now = Date()
        for i in network.neurons.indices {
            if network.neurons[i].currentCharge > 0 && !network.neurons[i].isFiring {
                network.neurons[i].currentCharge *= 0.98
                if network.neurons[i].currentCharge < 0.01 {
                    network.neurons[i].currentCharge = 0
                }
            } else if network.neurons[i].currentCharge < 0 {
                network.neurons[i].currentCharge *= 0.95
                if network.neurons[i].currentCharge > -0.01 {
                    network.neurons[i].currentCharge = 0
                }
            }
        }
        
        var needsPruning = false
        
        for i in network.synapses.indices {
            let synapse = network.synapses[i]
            if synapse.type == .excitatory {
                let timeSinceUsed = now.timeIntervalSince(synapse.lastUsedTimestamp)
                
                // Phase 3: Long-Term Depression (LTD)
                if timeSinceUsed > 5.0 {
                    if network.synapses[i].weight > 1.0 {
                        // Decay learned weights back down to base weight (1.0)
                        network.synapses[i].weight -= (0.05 * 0.016)
                        network.synapses[i].weight = max(1.0, network.synapses[i].weight)
                    }
                    
                    if network.synapses[i].weight < 0.15 {
                        needsPruning = true
                    }
                }
            }
        }
        
        if needsPruning {
            let prunedIDs = network.pruneWeakSynapses()
            if !prunedIDs.isEmpty {
                showStatus("Synapse faded completely", type: .info)
            }
        }
    }
    
    // MARK: - Learning & Consolidation Triggers
    
    func learnPattern() {
        showStatus("Learning pattern...", type: .success)
        let inputs = network.neurons.filter { network.outgoingSynapses(for: $0.id).isEmpty == false }
        guard !inputs.isEmpty else { return }
        
        // Fire inputs repeatedly
        for _ in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.1...0.6)) {
                for input in inputs {
                    self.fireNeuron(input.id)
                }
            }
        }
    }
    
    func triggerSleepConsolidation() {
        showStatus("Consolidating memory...", type: .success)
        network.consolidateMemory()
        network.applyHomeostasis()
        
        presetExplanation = "During sleep, your brain consolidates memory. Active connections are preserved and strengthened, while weak or unused ones are pruned to optimize the network."
        showPresetExplanation = true
    }
    
    // MARK: - Neuron Management
    
    func addNeuron(at position: CGPoint) {
        guard network.neurons.count < Self.maxNeurons else {
            showStatus("Maximum \(Self.maxNeurons) neurons reached", type: .warning)
            return
        }
        let neuron = Neuron(position: position)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons.append(neuron)
        }
        Task {
            await ConnectNeuronsTip.neuronsAddedEvent.donate()
        }
        showStatus("Neuron added", type: .success)
    }
    
    func moveNeuron(_ id: UUID, to position: CGPoint) {
        guard let index = network.neuronIndex(withID: id) else { return }
        network.neurons[index].position = position
    }
    
    func selectNeuron(_ id: UUID?) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedNeuronID = id
            selectedSynapseID = nil
        }
        if id != nil { triggerLightHaptic() }
    }
    
    func selectSynapse(_ id: UUID?) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedSynapseID = id
            selectedNeuronID = nil
        }
        if id != nil { triggerLightHaptic() }
    }
    
    func removeSynapse(_ id: UUID) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            for i in network.neurons.indices {
                network.neurons[i].connections.removeAll { $0 == id }
            }
            network.synapses.removeAll { $0.id == id }
            
            if selectedSynapseID == id {
                selectedSynapseID = nil
            }
        }
        showStatus("Connection removed", type: .info)
    }
    
    func updateThreshold(_ threshold: Double) {
        guard let id = selectedNeuronID,
              let index = network.neuronIndex(withID: id) else { return }
        network.neurons[index].threshold = threshold
    }
    
    func removeNeuron(_ id: UUID) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            // Collect synapses connected to this neuron
            let synapseIDs = Set(network.synapses.filter {
                $0.fromNeuronID == id || $0.toNeuronID == id
            }.map { $0.id })
            
            network.synapses.removeAll { synapseIDs.contains($0.id) }
            
            for i in network.neurons.indices {
                network.neurons[i].connections.removeAll { synapseIDs.contains($0) }
            }
            
            network.neurons.removeAll { $0.id == id }
            
            if selectedNeuronID == id {
                selectedNeuronID = nil
            }
        }
        showStatus("Neuron removed", type: .info)
    }
    
    // MARK: - Connection Management
    
    func enterConnectMode() {
        if let selected = selectedNeuronID {
            isConnecting = true
            connectingFromID = selected
            if let neuron = network.neuron(withID: selected) {
                connectingLineEnd = neuron.position
            }
            showStatus("Tap a second neuron to connect", type: .info)
        } else {
            isConnecting = true
            connectingFromID = nil
            connectingLineEnd = nil
            showStatus("Tap the first neuron", type: .info)
        }
    }
    
    func startConnecting(from neuronID: UUID) {
        isConnecting = true
        connectingFromID = neuronID
        if let neuron = network.neuron(withID: neuronID) {
            connectingLineEnd = neuron.position
        }
        showStatus("Tap a second neuron to connect", type: .info)
    }
    
    func updateConnectingLine(to point: CGPoint) {
        connectingLineEnd = point
    }
    
    func finishConnecting(to targetID: UUID?) {
        guard let fromID = connectingFromID,
              let toID = targetID else {
            cancelConnecting()
            return
        }
        
        guard fromID != toID else {
            cancelConnecting()
            showStatus("Cannot connect a neuron to itself", type: .warning)
            return
        }
        
        guard !network.hasSynapse(from: fromID, to: toID) else {
            cancelConnecting()
            showStatus("Connection already exists", type: .warning)
            return
        }
        
        // Show synapse type chooser
        pendingConnectionTarget = toID
        if let targetNeuron = network.neuron(withID: toID) {
            synapseTypeChooserPosition = targetNeuron.position
        }
        
        isConnecting = false
        connectingLineEnd = nil
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showSynapseTypeChooser = true
        }
    }
    
    func confirmConnection(type: SynapseType) {
        guard let fromID = connectingFromID,
              let toID = pendingConnectionTarget else {
            dismissSynapseTypeChooser()
            return
        }
        
        connectNeurons(from: fromID, to: toID, type: type)
        dismissSynapseTypeChooser()
    }
    
    func dismissSynapseTypeChooser() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showSynapseTypeChooser = false
        }
        connectingFromID = nil
        pendingConnectionTarget = nil
    }
    
    // MARK: - Remove Menu
    
    func showRemoveMenu(for id: UUID, isNeuron: Bool, at position: CGPoint) {
        if isConnecting || showSynapseTypeChooser { return }
        
        itemToRemove = (id, isNeuron)
        removeMenuPosition = position
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showRemoveMenu = true
        }
        triggerLightHaptic()
    }
    
    func dismissRemoveMenu() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showRemoveMenu = false
        }
        itemToRemove = nil
    }
    
    func confirmRemoveSelectedItem() {
        guard let item = itemToRemove else { return }
        
        if item.isNeuron {
            removeNeuron(item.id)
        } else {
            removeSynapse(item.id)
        }
        
        dismissRemoveMenu()
        triggerSuccessHaptic()
    }
    
    func cancelConnecting() {
        isConnecting = false
        connectingFromID = nil
        connectingLineEnd = nil
        showSynapseTypeChooser = false
        pendingConnectionTarget = nil
        showStatus("", type: .info)
    }
    
    func connectNeurons(from sourceID: UUID, to targetID: UUID, type: SynapseType = .excitatory) {
        guard sourceID != targetID else {
            showStatus("Cannot connect a neuron to itself", type: .warning)
            return
        }
        
        guard !network.hasSynapse(from: sourceID, to: targetID) else {
            showStatus("Connection already exists", type: .warning)
            return
        }
        
        let synapse = Synapse(fromNeuronID: sourceID, toNeuronID: targetID, type: type)
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            network.synapses.append(synapse)
            if let index = network.neuronIndex(withID: sourceID) {
                network.neurons[index].connections.append(synapse.id)
            }
        }
        Task {
            await FireNeuronTip.hasConnectedEvent.donate()
        }
        
        if !hasSeenSynapseTip {
            hasSeenSynapseTip = true
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showSynapseEducationModal = true
            }
        } else {
            showStatus(type == .inhibitory ? "Inhibitory synapse created" : "Synapse created", type: .success)
        }
    }
    
    // MARK: - Firing Logic
    
    func fireNeuron(_ id: UUID) {
        guard let index = network.neuronIndex(withID: id) else { return }
        guard !network.neurons[index].isCoolingDown else { return }
        
        // Infinite loop prevention
        let now = Date()
        let timeSinceLastFire = now.timeIntervalSince(network.neurons[index].lastFireTimestamp)
        if timeSinceLastFire > 1.0 {
            network.neurons[index].fireCountInWindow = 0
        }
        
        network.neurons[index].fireCountInWindow += 1
        network.neurons[index].lastFireTimestamp = now
        
        if network.neurons[index].fireCountInWindow > 3 {
            // Exceeded max fires per second: auto decay + block
            withAnimation(.easeOut(duration: 0.2)) {
                network.neurons[index].currentCharge = 0
            }
            return
        }
        
        // Set firing state
        withAnimation(.easeInOut(duration: 0.15)) {
            network.neurons[index].isFiring = true
            network.neurons[index].isCoolingDown = true
            network.neurons[index].hasFired = true
        }
        
        triggerHaptic()
        activationSequence.append(id)
        checkChallengeCompletion()
        
        // Propagate signal and manage lifecycle
        let task = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(200))
            guard let self, !Task.isCancelled else { return }
            self.propagateSignal(from: id)
            
            // Reset firing state
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            if let idx = self.network.neuronIndex(withID: id) {
                withAnimation(.easeOut(duration: 0.3)) {
                    self.network.neurons[idx].isFiring = false
                    self.network.neurons[idx].currentCharge = 0
                }
            }
            
            // Reset cooldown
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            if let idx = self.network.neuronIndex(withID: id) {
                self.network.neurons[idx].isCoolingDown = false
            }
        }
        activeTasks.append(task)
    }
    
    private func propagateSignal(from neuronID: UUID) {
        let outgoing = network.outgoingSynapses(for: neuronID)
        let now = Date()
        
        for synapse in outgoing {
            guard let synapseIndex = network.synapseIndex(withID: synapse.id) else { continue }
            
            // Mark last used
            network.synapses[synapseIndex].lastUsedTimestamp = now
            network.synapses[synapseIndex].activationCount += 1
            
            // Phase 4: Reaction Time Calculation
            let dynamicDelay = max(0.05, 0.3 - (network.synapses[synapseIndex].weight * 0.02))
            network.synapses[synapseIndex].transmissionDelay = dynamicDelay
            
            // Activate synapse visual
            withAnimation(.easeInOut(duration: 0.15)) {
                network.synapses[synapseIndex].isActive = true
            }
            
            // Deactivate after pulse based on transmission delay
            let delayMs = Int(dynamicDelay * 1000)
            let deactivateTask = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(delayMs + 300))
                guard let self, !Task.isCancelled else { return }
                if let idx = self.network.synapseIndex(withID: synapse.id) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        self.network.synapses[idx].isActive = false
                    }
                }
            }
            activeTasks.append(deactivateTask)
            
            // Accumulate charge on target after transmission delay
            DispatchQueue.main.asyncAfter(deadline: .now() + dynamicDelay) { [weak self] in
                guard let self = self else { return }
                guard let tIdx = self.network.neuronIndex(withID: synapse.toNeuronID) else { return }
                
                withAnimation(.easeInOut(duration: 0.2)) {
                    var newCharge = self.network.neurons[tIdx].currentCharge + synapse.weight
                    // For inhibitory, we allow it to go negative since it subtracts charge
                    if synapse.type == .inhibitory {
                        newCharge = max(-5.0, newCharge) 
                    }
                    self.network.neurons[tIdx].currentCharge = min(newCharge, self.network.neurons[tIdx].threshold)
                }
                
                // Check if threshold reached
                if self.network.neurons[tIdx].currentCharge >= self.network.neurons[tIdx].threshold {
                    self.fireNeuron(synapse.toNeuronID)
                    
                    // Phase 1: LTP Learning Rule
                    if synapse.type == .excitatory {
                        if let updatedSynapseIndex = self.network.synapseIndex(withID: synapse.id) {
                            withAnimation(.easeInOut) {
                                let plasticity = self.network.synapses[updatedSynapseIndex].plasticityFactor
                                let learningRate = self.network.neurons[tIdx].learningRate
                                self.network.synapses[updatedSynapseIndex].weight += plasticity * learningRate
                                self.network.synapses[updatedSynapseIndex].weight = min(self.network.synapses[updatedSynapseIndex].weight, 5.0)
                                
                                self.network.neurons[tIdx].threshold -= 0.05
                                self.network.neurons[tIdx].threshold = max(self.network.neurons[tIdx].threshold, 0.5)
                            }
                        }
                    }
                } else if synapse.type == .inhibitory {
                    self.checkChallengeCompletion()
                }
            }
        }
    }
    
    // MARK: - Haptic Feedback
    
    private func triggerHaptic() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
        #endif
    }
    
    func triggerLightHaptic() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
        #endif
    }
    
    private func triggerSuccessHaptic() {
        #if canImport(UIKit)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #endif
    }
    
    // MARK: - Challenge System
    
    func startChallenge(_ challenge: Challenge) {
        resetFiringState()
        currentChallenge = challenge
        challengeCompleted = false
        activationSequence = []
        showChallengeList = false
        showStatus("Challenge: \(challenge.title)", type: .info)
    }
    
    func dismissChallenge() {
        currentChallenge = nil
        challengeCompleted = false
        activationSequence = []
        showChallengeSuccess = false
    }
    
    private func resetFiringState() {
        for i in network.neurons.indices {
            network.neurons[i].hasFired = false
            network.neurons[i].currentCharge = 0
            network.neurons[i].isFiring = false
            network.neurons[i].isCoolingDown = false
        }
        activationSequence = []
    }
    
    func checkChallengeCompletion() {
        guard let challenge = currentChallenge, !challengeCompleted else { return }
        
        var completed = false
        
        switch challenge.objective {
        case .fireAllNeurons:
            if !network.neurons.isEmpty {
                completed = network.neurons.allSatisfy { $0.hasFired }
            }
            
        case .createChain(let length):
            if activationSequence.count == length {
                var isValidChain = true
                for i in 0..<(activationSequence.count - 1) {
                    if !network.hasSynapse(from: activationSequence[i], to: activationSequence[i + 1]) {
                        isValidChain = false
                        break
                    }
                }
                let uniqueCount = Set(activationSequence).count
                if uniqueCount != length {
                    isValidChain = false
                }
                completed = isValidChain
            }
            
        case .stopSignal:
            let hasInhibitory = network.synapses.contains { $0.type == .inhibitory }
            if hasInhibitory && !network.neurons.isEmpty {
                let firedCount = network.neurons.filter { $0.hasFired }.count
                let totalCount = network.neurons.count
                completed = firedCount > 0 && firedCount < totalCount && totalCount >= 3
            }
            
        case .buildHub(let connections):
            for neuron in network.neurons where neuron.hasFired {
                let outgoing = network.outgoingSynapses(for: neuron.id)
                if outgoing.count >= connections {
                    let allTargetsFired = outgoing.allSatisfy { synapse in
                        network.neuron(withID: synapse.toNeuronID)?.hasFired == true
                    }
                    if allTargetsFired {
                        completed = true
                        break
                    }
                }
            }
            
        case .convergence:
            for neuron in network.neurons where neuron.hasFired {
                let incoming = network.synapses.filter { $0.toNeuronID == neuron.id && $0.type == .excitatory }
                if incoming.count >= 2 {
                    let sourcesFired = incoming.filter { synapse in
                        network.neuron(withID: synapse.fromNeuronID)?.hasFired == true
                    }
                    if sourcesFired.count >= 2 {
                        completed = true
                        break
                    }
                }
            }
            
        case .synapticStrengthening(let targetWeight):
            if network.synapses.contains(where: { $0.weight >= targetWeight }) {
                completed = true
            }
            
        case .oscillationLoop:
            if activationSequence.count > 6 && Set(activationSequence).count < activationSequence.count {
                completed = true
            }
            
        case .plasticityDecay:
            let usedRecent = network.synapses.contains(where: { Date().timeIntervalSince($0.lastUsedTimestamp) < 2.0 && $0.weight > 1.2 })
            if usedRecent {
                completed = true
            }
            
        case .signalSpeedOptimization:
            if !network.neurons.isEmpty && network.neurons.allSatisfy({ $0.hasFired }) {
                let fastRoutings = network.synapses.filter { $0.transmissionDelay < 0.2 }
                if fastRoutings.count > 0 {
                    completed = true
                }
            }
            
        case .neuralEfficiency:
            if !network.neurons.isEmpty && network.neurons.allSatisfy({ $0.hasFired }) {
                completed = true
            }
        }
        
        if completed {
            challengeCompleted = true
            completedChallengeIDs.insert(challenge.id)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showChallengeSuccess = true
            }
            triggerSuccessHaptic()
        }
    }
    
    // MARK: - Preset Networks
    
    func loadReflexArc() {
        resetNetwork()
        let sensory = Neuron(position: CGPoint(x: 200, y: 300), threshold: 0.5)
        let inter = Neuron(position: CGPoint(x: 450, y: 200), threshold: 1.0)
        let motor = Neuron(position: CGPoint(x: 700, y: 300), threshold: 1.0)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [sensory, inter, motor]
        }
        
        connectNeurons(from: sensory.id, to: inter.id, type: .excitatory)
        connectNeurons(from: inter.id, to: motor.id, type: .excitatory)
        
        presetExplanation = "This is a simple reflex pathway. Signals travel from the sensory neuron through an interneuron to the motor neuron — just like when you touch something hot and pull your hand away!"
        showPresetExplanation = true
    }
    
    func loadChainReaction() {
        resetNetwork()
        let positions: [CGPoint] = [
            CGPoint(x: 100, y: 300),
            CGPoint(x: 250, y: 300),
            CGPoint(x: 400, y: 300),
            CGPoint(x: 550, y: 300),
            CGPoint(x: 700, y: 300)
        ]
        
        let neurons = positions.map { Neuron(position: $0, threshold: 1.0, currentCharge: 0.0) }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = neurons
        }
        
        for i in 0..<(neurons.count - 1) {
            connectNeurons(from: neurons[i].id, to: neurons[i + 1].id, type: .excitatory)
        }
        
        presetExplanation = "A chain reaction demonstrates how neurons pass signals sequentially. Each neuron fires only when enough signal reaches it."
        showPresetExplanation = true
    }
    
    func loadBalancedCircuit() {
        resetNetwork()
        let excitatory1 = Neuron(position: CGPoint(x: 250, y: 200), threshold: 1.0)
        let excitatory2 = Neuron(position: CGPoint(x: 550, y: 200), threshold: 1.0)
        let target = Neuron(position: CGPoint(x: 400, y: 400), threshold: 1.0)
        let inhibitor = Neuron(position: CGPoint(x: 700, y: 400), threshold: 0.5)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [excitatory1, excitatory2, target, inhibitor]
        }
        
        connectNeurons(from: excitatory1.id, to: target.id, type: .excitatory)
        connectNeurons(from: excitatory2.id, to: target.id, type: .excitatory)
        connectNeurons(from: inhibitor.id, to: target.id, type: .inhibitory)
        
        presetExplanation = "A balanced circuit with excitation and inhibition. Two neurons excite the target while one inhibits it. The target only fires when excitation overcomes inhibition — this is how your brain makes decisions!"
        showPresetExplanation = true
    }
    
    func loadLoopNetwork() {
        resetNetwork()
        let neuronA = Neuron(position: CGPoint(x: 300, y: 200), threshold: 1.0)
        let neuronB = Neuron(position: CGPoint(x: 600, y: 200), threshold: 1.0)
        let neuronC = Neuron(position: CGPoint(x: 600, y: 450), threshold: 1.0)
        let neuronD = Neuron(position: CGPoint(x: 300, y: 450), threshold: 1.0)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [neuronA, neuronB, neuronC, neuronD]
        }
        
        connectNeurons(from: neuronA.id, to: neuronB.id, type: .excitatory)
        connectNeurons(from: neuronB.id, to: neuronC.id, type: .excitatory)
        connectNeurons(from: neuronC.id, to: neuronD.id, type: .excitatory)
        connectNeurons(from: neuronD.id, to: neuronA.id, type: .excitatory)
        
        presetExplanation = "A loop network where signals cycle through neurons. Loops like this help maintain working memory — the brain keeps information active by circulating signals! Note: cooldown prevents infinite loops."
        showPresetExplanation = true
    }
    
    func loadFeedbackLoop() {
        resetNetwork()
        let source = Neuron(position: CGPoint(x: 200, y: 300), threshold: 1.0)
        let process1 = Neuron(position: CGPoint(x: 450, y: 200), threshold: 1.0)
        let process2 = Neuron(position: CGPoint(x: 450, y: 400), threshold: 1.0)
        let output = Neuron(position: CGPoint(x: 700, y: 300), threshold: 1.5)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [source, process1, process2, output]
        }
        
        connectNeurons(from: source.id, to: process1.id, type: .excitatory)
        connectNeurons(from: source.id, to: process2.id, type: .excitatory)
        connectNeurons(from: process1.id, to: output.id, type: .excitatory)
        connectNeurons(from: process2.id, to: output.id, type: .excitatory)
        connectNeurons(from: output.id, to: source.id, type: .inhibitory)
        
        presetExplanation = "A Negative Feedback Loop. The source excites parallel processors, which then excite the output. Once the output fires, it sends an inhibitory signal back to the source to suppress further firing, regulating the circuit's activity."
        showPresetExplanation = true
    }
    
    func loadCentralHub() {
        resetNetwork()
        let hub = Neuron(position: CGPoint(x: 450, y: 300), threshold: 2.0)
        
        // Peripheral neurons in a circle
        let r: CGFloat = 150
        let peripherals = (0..<6).map { i -> Neuron in
            let angle = CGFloat(i) * CGFloat.pi / 3.0
            return Neuron(position: CGPoint(x: 450 + r * cos(angle), y: 300 + r * sin(angle)), threshold: 1.0)
        }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [hub] + peripherals
        }
        
        // 3 feeding in, 3 feeding out
        for i in 0..<3 {
            connectNeurons(from: peripherals[i].id, to: hub.id, type: .excitatory)
        }
        for i in 3..<6 {
            connectNeurons(from: hub.id, to: peripherals[i].id, type: .excitatory)
        }
        
        presetExplanation = "A Central Hub or Integration center. Multiple inputs converge on a single hub neuron with a high threshold. It must integrate signals from multiple sources before it fires and distributes the signal to multiple outputs."
        showPresetExplanation = true
    }
    
    func loadInhibitoryGate() {
        resetNetwork()
        let sensory = Neuron(position: CGPoint(x: 200, y: 300), threshold: 1.0)
        let inter = Neuron(position: CGPoint(x: 450, y: 300), threshold: 1.0)
        let motor = Neuron(position: CGPoint(x: 700, y: 300), threshold: 1.0)
        let gate = Neuron(position: CGPoint(x: 450, y: 150), threshold: 1.0)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [sensory, inter, motor, gate]
        }
        
        connectNeurons(from: sensory.id, to: inter.id, type: .excitatory)
        connectNeurons(from: inter.id, to: motor.id, type: .excitatory)
        connectNeurons(from: gate.id, to: inter.id, type: .inhibitory)
        
        presetExplanation = "An Inhibitory Gate (Pain Gate mechanism). A primary signal flows from sensory to motor. But if the 'Gate' neuron fires, it inhibits the interneuron, effectively blocking the main signal from reaching the output."
        showPresetExplanation = true
    }
    
    func loadParallelProcessing() {
        resetNetwork()
        let start = Neuron(position: CGPoint(x: 150, y: 300), threshold: 1.0)
        let end = Neuron(position: CGPoint(x: 750, y: 300), threshold: 1.5)
        
        let path1 = [
            Neuron(position: CGPoint(x: 350, y: 150), threshold: 1.0),
            Neuron(position: CGPoint(x: 550, y: 150), threshold: 1.0)
        ]
        
        let path2 = [
            Neuron(position: CGPoint(x: 350, y: 450), threshold: 1.0),
            Neuron(position: CGPoint(x: 550, y: 450), threshold: 1.0)
        ]
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [start, end] + path1 + path2
        }
        
        connectNeurons(from: start.id, to: path1[0].id, type: .excitatory)
        connectNeurons(from: path1[0].id, to: path1[1].id, type: .excitatory)
        connectNeurons(from: path1[1].id, to: end.id, type: .excitatory)
        
        connectNeurons(from: start.id, to: path2[0].id, type: .excitatory)
        connectNeurons(from: path2[0].id, to: path2[1].id, type: .excitatory)
        connectNeurons(from: path2[1].id, to: end.id, type: .excitatory)
        
        presetExplanation = "Parallel Processing. The same signal is split and processed simultaneously across two different pathways before converging back together. This provides redundancy and faster complex processing."
        showPresetExplanation = true
    }
    
    func loadOscillatorCircuit() {
        resetNetwork()
        // A simple Central Pattern Generator (CPG)
        let leftNode = Neuron(position: CGPoint(x: 300, y: 300), threshold: 1.0)
        let rightNode = Neuron(position: CGPoint(x: 600, y: 300), threshold: 1.0)
        let leftMotor = Neuron(position: CGPoint(x: 200, y: 450), threshold: 1.0)
        let rightMotor = Neuron(position: CGPoint(x: 700, y: 450), threshold: 1.0)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            network.neurons = [leftNode, rightNode, leftMotor, rightMotor]
        }
        
        connectNeurons(from: leftNode.id, to: rightNode.id, type: .inhibitory)
        connectNeurons(from: rightNode.id, to: leftNode.id, type: .inhibitory)
        connectNeurons(from: leftNode.id, to: leftMotor.id, type: .excitatory)
        connectNeurons(from: rightNode.id, to: rightMotor.id, type: .excitatory)
        
        presetExplanation = "A Half-Center Oscillator. This circuit produces alternating rhythmic activity (like walking). When one side fires, it excites its motor output while simultaneously inhibiting the other side. As it fatigues, the other side takes over."
        showPresetExplanation = true
    }
    
    // MARK: - Reset
    
    func resetNetwork() {
        // Cancel all active firing/propagation tasks
        for task in activeTasks {
            task.cancel()
        }
        activeTasks.removeAll()
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            network = BrainNetwork()
            selectedNeuronID = nil
            selectedSynapseID = nil
            isConnecting = false
            connectingFromID = nil
            connectingLineEnd = nil
            showSynapseTypeChooser = false
            pendingConnectionTarget = nil
            
            canvasScale = 1.0
            canvasOffset = .zero
            lastScale = 1.0
            lastOffset = .zero
        }
        showStatus("Network reset", type: .info)
    }
    
    // MARK: - Helpers
    
    func neuronAt(_ point: CGPoint, tolerance: CGFloat = 30) -> UUID? {
        // Check closest neuron within tolerance
        var closestID: UUID?
        var closestDistance: CGFloat = tolerance
        
        for neuron in network.neurons {
            let dx = neuron.position.x - point.x
            let dy = neuron.position.y - point.y
            let distance = sqrt(dx * dx + dy * dy)
            if distance < closestDistance {
                closestDistance = distance
                closestID = neuron.id
            }
        }
        return closestID
    }
    
    var selectedNeuronThreshold: Double {
        guard let id = selectedNeuronID,
              let neuron = network.neuron(withID: id) else { return 1.0 }
        return neuron.threshold
    }
    
    func showStatus(_ message: String, type: StatusType = .info) {
        statusMessage = message
        statusType = type
        if !message.isEmpty {
            let task = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(2))
                guard let self, !Task.isCancelled else { return }
                if self.statusMessage == message {
                    withAnimation(.easeOut(duration: 0.3)) {
                        self.statusMessage = ""
                    }
                }
            }
            activeTasks.append(task)
        }
    }
}
