import TipKit
import SwiftUI

@available(iOS 17.0, *)
struct AddNeuronTip: Tip {
    var title: Text {
        Text("Add Your First Neuron")
    }
    
    var message: Text? {
        Text("Tap anywhere on the empty space to place a neuron. Neurons are the building blocks of the brain!")
    }
    
    var image: Image? {
        Image(systemName: "plus.circle")
    }
}

@available(iOS 17.0, *)
struct ConnectNeuronsTip: Tip {
    static let neuronsAddedEvent = Event(id: "neuronsAddedEvent")
    
    var title: Text {
        Text("Connect the Neurons")
    }
    
    var message: Text? {
        Text("To build a neural circuit, select your first neuron, click connect, and select another. Signals travel along synapses.")
    }
    
    var image: Image? {
        Image(systemName: "link")
    }
    
    var rules: [Rule] {
        #Rule(Self.neuronsAddedEvent) {
            $0.donations.count >= 2
        }
    }
}

@available(iOS 17.0, *)
struct FireNeuronTip: Tip {
    static let hasConnectedEvent = Event(id: "hasConnectedEvent")
    
    var title: Text {
        Text("Neurons Fire When Threshold is Reached")
    }
    
    var message: Text? {
        Text("When a neuron’s charge reaches its threshold, it fires and sends signals to connected neurons. Tap a neuron to fire it manually.")
    }
    
    var image: Image? {
        Image(systemName: "bolt.fill")
    }
    
    var rules: [Rule] {
        #Rule(Self.hasConnectedEvent) {
            $0.donations.count >= 1
        }
    }
}

@available(iOS 17.0, *)
struct InhibitorySynapseTip: Tip {
    static let challengeStartedEvent = Event(id: "challengeStartedEvent")
    
    var title: Text {
        Text("Inhibitory Connections")
    }
    
    var message: Text? {
        Text("Not all synapses are excitatory. Inhibitory synapses decrease the target neuron's charge, preventing it from firing.")
    }
    
    var image: Image? {
        Image(systemName: "minus.circle.fill")
    }
    
    var rules: [Rule] {
        #Rule(Self.challengeStartedEvent) {
            $0.donations.count >= 1
        }
    }
}
