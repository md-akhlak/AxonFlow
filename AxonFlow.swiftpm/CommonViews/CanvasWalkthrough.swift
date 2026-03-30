import SwiftUI

enum ButtonType: Int, Hashable, CaseIterable {
    case reset = 0
    case add
    case connect
    case challenges
    case examples
    case bioView
    case learn
    case sleep
    case delete
    case threshold
    
    var title: String {
        switch self {
        case .reset: return "Reset"
        case .add: return "Add"
        case .connect: return "Connect"
        case .challenges: return "Challenges"
        case .examples: return "Examples"
        case .bioView: return "Bio View"
        case .learn: return "Learn"
        case .sleep: return "Sleep"
        case .delete: return "Delete"
        case .threshold: return "Threshold"
        }
    }
    
    var description: String {
        switch self {
        case .reset: return "Clear the canvas and start fresh."
        case .add: return "Create a new thought node in your brain canvas."
        case .connect: return "Link two nodes together to form a pathway."
        case .challenges: return "Take on guided scenarios and test your network."
        case .examples: return "Load pre-built networks to see how they work."
        case .bioView: return "Toggle immersive biological visualization."
        case .learn: return "Train your network with sensory inputs."
        case .sleep: return "Consolidate memory and strengthen important links."
        case .delete: return "Remove a selected node or connection."
        case .threshold: return "Adjust how much input a node needs to fire."
        }
    }
}

class CanvasWalkthroughManager: ObservableObject {
    @Published var showIntro: Bool = false
    @Published var showTooltip: Bool = false
    @Published var currentStep: Int = 0
    
    let totalSteps = ButtonType.allCases.count
    
    func start() {
        showIntro = true
    }
    
    func continueFromIntro() {
        showIntro = false
        withAnimation(.easeInOut) {
            showTooltip = true
            currentStep = 0
        }
    }
    
    func nextStep() {
        if currentStep < totalSteps - 1 {
            withAnimation(.easeInOut(duration: 0.25)) {
                currentStep += 1
            }
        } else {
            finish()
        }
    }
    
    func skip() {
        finish()
    }
    
    func finish() {
        withAnimation(.easeInOut(duration: 0.25)) {
            showIntro = false
            showTooltip = false
        }
        UserDefaults.standard.set(true, forKey: "hasSeenCanvasWalkthrough")
    }
}

struct ButtonFramePreferenceKey: PreferenceKey {
    static var defaultValue: [ButtonType: Anchor<CGRect>] { [:] }
    
    static func reduce(value: inout [ButtonType: Anchor<CGRect>], nextValue: () -> [ButtonType: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

@available(iOS 17.0, *)
struct WalkthroughIntroView: View {
    @ObservedObject var walkthrough: CanvasWalkthroughManager
    
    var body: some View {
        ZStack {
            // Dark blurred background overlay
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
            
            // Center card modal
            VStack(spacing: 20) {
                Text("Welcome to Your Brain Canvas")
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                
                Text("This space represents your mental state.\nConnect nodes, take challenges, learn, sleep, and explore how your brain evolves.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal)
                
                HStack(spacing: 16) { 
                    Button(action: walkthrough.continueFromIntro) {
                        Text("Continue")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 24)
                            .background(Color.blue)
                            .clipShape(Capsule())
                    }
                }
                .padding(.top, 10)
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(white: 0.15))
                    .shadow(color: .black.opacity(0.5), radius: 20)
            )
            .frame(maxWidth: 400)
            .padding()
        }
        .transition(.opacity)
        .zIndex(1000)
    }
}

@available(iOS 17.0, *)
struct WalkthroughTooltipView: View {
    @ObservedObject var walkthrough: CanvasWalkthroughManager
    let preferences: [ButtonType: Anchor<CGRect>]
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                // Semi-transparent dark overlay mapping background taps
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .allowsHitTesting(true)
                
                if let type = ButtonType(rawValue: walkthrough.currentStep),
                   let anchor = preferences[type] {
                    let frame = proxy[anchor]
                    
                    tooltipBubble(for: type)
                        .position(x: frame.midX, y: frame.minY - 75)
                        // Removed .transition and .id so the position changes smoothly animate
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: walkthrough.currentStep)
        .zIndex(999)
    }
    
    @ViewBuilder
    private func tooltipBubble(for type: ButtonType) -> some View {
        VStack(spacing: 8) {
            Text(type.title)
                .font(.headline)
                .foregroundStyle(.white)
            
            Text(type.description)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: 12) {
                Button(action: walkthrough.skip) {
                    Text("Skip")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                }
                
                Button(action: walkthrough.nextStep) {
                    Text(walkthrough.currentStep < walkthrough.totalSteps - 1 ? "Next" : "Finish")
                        .font(.footnote).bold()
                        .foregroundStyle(.white)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 16)
                        .background(Color.blue)
                        .clipShape(Capsule())
                }
            }
            .padding(.top, 4)
            
            // Down Arrow
            Triangle()
                .fill(Color(white: 0.2))
                .frame(width: 16, height: 8)
                .rotationEffect(.degrees(180))
                .offset(y: 12)
        }
        .padding(16)
        .frame(width: 220)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(white: 0.2))
                .shadow(color: .black.opacity(0.4), radius: 10, y: 5)
        )
        // Accessibility
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Tooltip for \(type.title). \(type.description)")
    }
}

fileprivate struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
