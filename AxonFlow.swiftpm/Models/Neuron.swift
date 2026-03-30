import SwiftUI

struct Neuron: Identifiable, Sendable {
    let id: UUID
    var position: CGPoint
    var currentCharge: Double
    var isFiring: Bool
    var threshold: Double
    var baseThreshold: Double
    var isCoolingDown: Bool
    var connections: [UUID]
    var hasFired: Bool
    
    // Engine Enhancements
    var lastFireTimestamp: Date
    var fireCountInWindow: Int
    let colorHue: Double
    
    var learningRate: Double
    var fireCount: Int
    
    init(
        id: UUID = UUID(),
        position: CGPoint,
        threshold: Double = 1.0,
        baseThreshold: Double = 1.0,
        currentCharge: Double = 0.0,
        isFiring: Bool = false,
        isCoolingDown: Bool = false,
        connections: [UUID] = [],
        hasFired: Bool = false,
        lastFireTimestamp: Date = Date.distantPast,
        fireCountInWindow: Int = 0,
        learningRate: Double = 0.05,
        fireCount: Int = 0,
        colorHue: Double? = nil
    ) {
        self.id = id
        self.position = position
        self.threshold = threshold
        self.baseThreshold = baseThreshold
        self.currentCharge = currentCharge
        self.isFiring = isFiring
        self.isCoolingDown = isCoolingDown
        self.connections = connections
        self.hasFired = hasFired
        self.lastFireTimestamp = lastFireTimestamp
        self.fireCountInWindow = fireCountInWindow
        self.learningRate = learningRate
        self.fireCount = fireCount
        self.colorHue = colorHue ?? Double.random(in: 0...1)
    }
    
    /// Normalized charge level (0...1) for visual indicators
    var chargeRatio: Double {
        guard threshold > 0 else { return 0 }
        return min(max(currentCharge / threshold, 0), 1.0)
    }
    
    /// Human-readable label for accessibility
    var accessibilityDescription: String {
        if isFiring {
            return "Neuron, firing"
        } else if isCoolingDown {
            return "Neuron, cooling down"
        } else if currentCharge > 0 {
            return "Neuron, charge \(Int(chargeRatio * 100)) percent"
        } else {
            return "Neuron, idle"
        }
    }
}
