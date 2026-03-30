import Foundation

struct BrainNetwork: Sendable {
    var neurons: [Neuron] = [] {
        didSet { rebuildNeuronIndex() }
    }
    var synapses: [Synapse] = [] {
        didSet { rebuildSynapseIndex() }
    }
    
    // MARK: - Index Caches for O(1) Lookup
    
    /// Maps neuron UUID → index in `neurons` array
    private var neuronIndexMap: [UUID: Int] = [:]
    /// Maps synapse UUID → index in `synapses` array
    private var synapseIndexMap: [UUID: Int] = [:]
    
    // MARK: - Lookups
    
    func neuron(withID id: UUID) -> Neuron? {
        guard let index = neuronIndexMap[id],
              index < neurons.count else { return nil }
        return neurons[index]
    }
    
    func neuronIndex(withID id: UUID) -> Int? {
        guard let index = neuronIndexMap[id],
              index < neurons.count,
              neurons[index].id == id else {
            // Fallback linear scan if cache is stale
            return neurons.firstIndex { $0.id == id }
        }
        return index
    }
    
    func synapse(withID id: UUID) -> Synapse? {
        guard let index = synapseIndexMap[id],
              index < synapses.count else { return nil }
        return synapses[index]
    }
    
    func synapseIndex(withID id: UUID) -> Int? {
        guard let index = synapseIndexMap[id],
              index < synapses.count,
              synapses[index].id == id else {
            return synapses.firstIndex { $0.id == id }
        }
        return index
    }
    
    func outgoingSynapses(for neuronID: UUID) -> [Synapse] {
        synapses.filter { $0.fromNeuronID == neuronID }
    }
    
    func hasSynapse(from: UUID, to: UUID) -> Bool {
        synapses.contains { $0.fromNeuronID == from && $0.toNeuronID == to }
    }
    
    // MARK: - Plasticity & Consolidation
    
    mutating func consolidateMemory() {
        let now = Date()
        for i in synapses.indices {
            // Only affect excitatory synapses
            guard synapses[i].type == .excitatory else { continue }
            
            let timeSinceUsed = now.timeIntervalSince(synapses[i].lastUsedTimestamp)
            
            // Recently activated synapses get stronger during sleep
            if timeSinceUsed < 10.0 {
                synapses[i].weight += 0.1
            } else {
                // Unused ones weaken slightly
                synapses[i].weight -= 0.05
            }
            
            // Clamp weights
            synapses[i].weight = min(max(synapses[i].weight, 0.1), 5.0)
        }
    }
    
    mutating func applyHomeostasis() {
        let excitatory = synapses.filter { $0.type == .excitatory }
        guard !excitatory.isEmpty else { return }
        
        let avgWeight = excitatory.reduce(0) { $0 + $1.weight } / Double(excitatory.count)
        
        if avgWeight > 3.5 {
            for i in synapses.indices where synapses[i].type == .excitatory {
                synapses[i].weight -= 0.1
                synapses[i].weight = max(synapses[i].weight, 0.1) // Don't let it disappear completely from homeostasis alone
            }
        }
    }
    
    mutating func pruneWeakSynapses() -> [UUID] {
        let weakSynapses = synapses.filter { $0.type == .excitatory && $0.weight < 0.15 }
        let weakIDs = Set(weakSynapses.map { $0.id })
        
        if !weakIDs.isEmpty {
            synapses.removeAll { weakIDs.contains($0.id) }
            for i in neurons.indices {
                neurons[i].connections.removeAll { weakIDs.contains($0) }
            }
        }
        return Array(weakIDs)
    }
    
    // MARK: - Index Rebuilding
    
    private mutating func rebuildNeuronIndex() {
        neuronIndexMap = Dictionary(
            uniqueKeysWithValues: neurons.enumerated().map { ($1.id, $0) }
        )
    }
    
    private mutating func rebuildSynapseIndex() {
        synapseIndexMap = Dictionary(
            uniqueKeysWithValues: synapses.enumerated().map { ($1.id, $0) }
        )
    }
}
