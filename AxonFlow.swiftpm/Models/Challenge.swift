import Foundation

enum ChallengeObjective: Sendable {
    case fireAllNeurons
    case createChain(length: Int)
    case stopSignal
    case buildHub(connections: Int)
    case convergence
    case synapticStrengthening(targetWeight: Double)
    case oscillationLoop
    case plasticityDecay
    case signalSpeedOptimization
    case neuralEfficiency
}

struct Challenge: Identifiable, Sendable {
    let id: UUID
    let title: String
    let description: String
    let objective: ChallengeObjective
    let explanation: String
    let biologicalUse: String
    let howToMake: String
    let whatHappens: String
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        objective: ChallengeObjective,
        explanation: String,
        biologicalUse: String,
        howToMake: String,
        whatHappens: String
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.objective = objective
        self.explanation = explanation
        self.biologicalUse = biologicalUse
        self.howToMake = howToMake
        self.whatHappens = whatHappens
    }
    
    static let allChallenges: [Challenge] = [
        Challenge(
            title: "Fire All Neurons",
            description: "Make every neuron in the network fire at least once.",
            objective: .fireAllNeurons,
            explanation: "You activated every neuron in the network!",
            biologicalUse: "Widespread activation patterns are involved in complex thoughts and emotions.",
            howToMake: "Connect a source neuron to every other neuron on the canvas, or build a chain that reaches all of them.",
            whatHappens: "When you fire the first neuron, the signal will propagate through the connections until every single neuron has fired."
        ),
        Challenge(
            title: "Chain Reaction",
            description: "Create a chain of 4 neurons where each one triggers the next in sequence.",
            objective: .createChain(length: 4),
            explanation: "You created a successful neural chain reaction!",
            biologicalUse: "Sequential firing is how reflexes work — signals travel from sensory neurons to the brain and back down to muscles.",
            howToMake: "Place 4 neurons in a line and connect them one by one (A->B, B->C, C->D), ensuring they are excitatory.",
            whatHappens: "Firing the first neuron will cause a step-by-step cascade, lighting up each neuron in the chain one after another."
        ),
        Challenge(
            title: "Stop the Signal",
            description: "Use an inhibitory connection to prevent a signal from reaching the last neuron.",
            objective: .stopSignal,
            explanation: "You used inhibition to block a signal!",
            biologicalUse: "Inhibitory neurons are crucial - they prevent the brain from becoming overexcited, help filter information, and stop unwanted movements.",
            howToMake: "Create a chain of neurons, but make one connection inhibitory (red) by tapping the synapse and changing its type.",
            whatHappens: "The signal will travel down the chain but stop at the inhibitory connection, preventing the final neuron from firing."
        ),
        Challenge(
            title: "Hub Network",
            description: "Create a single hub neuron that connects to 3 or more other neurons, then fire it.",
            objective: .buildHub(connections: 3),
            explanation: "You built a hub neuron!",
            biologicalUse: "Hub neurons act as relay centers, distributing signals across many regions to enable complex coordination and synchronized activity.",
            howToMake: "Connect one central neuron to at least 3 other target neurons directly.",
            whatHappens: "When the central hub neuron fires, it will broadcast its signal to all 3+ connected neurons simultaneously."
        ),
        Challenge(
            title: "Convergence",
            description: "Make 2 or more neurons send their signals into a single target neuron.",
            objective: .convergence,
            explanation: "You achieved convergence!",
            biologicalUse: "The brain integrates information by having multiple sensory inputs converge onto decision neurons, combining signals before responding.",
            howToMake: "Connect 2 or more different neurons to the exact same target neuron. Fire the source neurons so their signals add up.",
            whatHappens: "The target neuron will collect the incoming charges. Once the combined charge passes its threshold, it will fire!"
        ),
        Challenge(
            title: "Hebbian Learning",
            description: "Repeatedly fire two connected neurons to increase their synaptic weight. Reach 2.0+!",
            objective: .synapticStrengthening(targetWeight: 2.0),
            explanation: "Neurons that fire together, wire together!",
            biologicalUse: "This is the fundamental basis of neuroplasticity, memory formation, and learning.",
            howToMake: "Connect two neurons. Repeatedly fire the first neuron so the second neuron fires right after it. Do this several times!",
            whatHappens: "You will see the synapse grow thicker and glow brighter, eventually reaching a weight of 2.0+ as the connection strengthens."
        ),
        Challenge(
            title: "Feedback Loop",
            description: "Build a feedback loop that controls its own oscillation.",
            objective: .oscillationLoop,
            explanation: "You built a sustaining loop!",
            biologicalUse: "Oscillation loops are common in rhythmic biological processes like breathing, walking, and maintaining heartbeat rhythms.",
            howToMake: "Connect a few neurons in a circle (e.g., A->B->C->A). You may need to use an inhibitory connection to keep the charge from exploding.",
            whatHappens: "The signal will travel in a continuous loop, keeping the circuit active without needing external input."
        ),
        Challenge(
            title: "Plasticity Decay",
            description: "Use an existing connection frequently to prevent its weight from decaying away.",
            objective: .plasticityDecay,
            explanation: "You prevented the synapse from decaying!",
            biologicalUse: "Synapses weaken and decay if not used ('Use it or lose it'). This process prunes unused connections to keep the brain efficient.",
            howToMake: "Create a connection and let it sit idle. As it starts to fade, fire the source neuron again to refresh its strength.",
            whatHappens: "You'll observe the connection gradually fading away. Firing it will restore its strength and reset the decay timer."
        ),
        Challenge(
            title: "Speed Optimization",
            description: "Optimize the pathway so the total transmission delay is minimized.",
            objective: .signalSpeedOptimization,
            explanation: "You optimized the neural pathway!",
            biologicalUse: "Myelination (insulation around axons) speeds up electrical signals in the brain, allowing rapid reflexes and fast processing.",
            howToMake: "Find the shortest, most direct path between the start and end neurons, avoiding unnecessary intermediate stops.",
            whatHappens: "The signal will travel much faster to the destination, minimizing the total transmission delay."
        ),
        Challenge(
            title: "Neural Efficiency",
            description: "Fire all neurons using the minimum total energy cost.",
            objective: .neuralEfficiency,
            explanation: "You achieved maximum efficiency!",
            biologicalUse: "The brain is highly optimized to compute complex tasks efficiently while minimizing caloric burn and energy waste.",
            howToMake: "Connect all neurons using the absolute minimum number of total synapses needed to reach them all.",
            whatHappens: "All neurons will fire successfully, but you'll use less 'energy' (fewer connections and firings) to achieve it."
        )
    ]
}
