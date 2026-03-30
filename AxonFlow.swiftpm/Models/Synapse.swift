import Foundation

enum SynapseType: Sendable {
    case excitatory
    case inhibitory
    
    var label: String {
        switch self {
        case .excitatory: return "Excitatory"
        case .inhibitory: return "Inhibitory"
        }
    }
}

struct Synapse: Identifiable, Sendable {
    let id: UUID
    let fromNeuronID: UUID
    let toNeuronID: UUID
    var weight: Double
    var isActive: Bool
    var type: SynapseType
    
    // Addition for Engine Enhancements & Learning Simulation
    var transmissionDelay: Double
    var lastUsedTimestamp: Date
    var plasticityFactor: Double
    var activationCount: Int
    
    init(
        id: UUID = UUID(),
        fromNeuronID: UUID,
        toNeuronID: UUID,
        type: SynapseType = .excitatory,
        weight: Double? = nil,
        isActive: Bool = false,
        transmissionDelay: Double = 0.3,
        lastUsedTimestamp: Date = Date(),
        plasticityFactor: Double = 0.1,
        activationCount: Int = 0
    ) {
        self.id = id
        self.fromNeuronID = fromNeuronID
        self.toNeuronID = toNeuronID
        self.type = type
        self.weight = weight ?? (type == .inhibitory ? -1.0 : 1.0)
        self.isActive = isActive
        self.transmissionDelay = transmissionDelay
        self.lastUsedTimestamp = lastUsedTimestamp
        self.plasticityFactor = plasticityFactor
        self.activationCount = activationCount
    }
    
    /// Human-readable label for accessibility
    var accessibilityDescription: String {
        let state = isActive ? "active" : "inactive"
        return "\(type.label) connection, \(state)"
    }
}
