import SwiftUI

// MARK: - Shared Curve Utilities

/// Computes a quadratic bezier control point for a curved synapse path
func synapseControlPoint(from: CGPoint, to: CGPoint) -> CGPoint {
    let midX = (from.x + to.x) / 2.0
    let midY = (from.y + to.y) / 2.0
    let dx = to.x - from.x
    let dy = to.y - from.y
    let distance = sqrt(dx * dx + dy * dy)
    let offset = min(distance * 0.2, 50)
    let nx = -dy / max(distance, 1)
    let ny = dx / max(distance, 1)
    return CGPoint(x: midX + nx * offset, y: midY + ny * offset)
}

/// Evaluates position along a quadratic bezier curve
func quadBezierPoint(t: CGFloat, p0: CGPoint, p1: CGPoint, p2: CGPoint) -> CGPoint {
    let oneMinusT = 1 - t
    let x = oneMinusT * oneMinusT * p0.x + 2 * oneMinusT * t * p1.x + t * t * p2.x
    let y = oneMinusT * oneMinusT * p0.y + 2 * oneMinusT * t * p1.y + t * t * p2.y
    return CGPoint(x: x, y: y)
}

// MARK: - Synapse View

struct SynapseView: View {
    let synapse: Synapse
    let fromPosition: CGPoint
    let toPosition: CGPoint
    let isSelected: Bool
    let isImmersionMode: Bool
    let canvasScale: CGFloat
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    var body: some View {
        ZStack {
            // Wide invisible tap target
            SynapsePath(from: fromPosition, to: toPosition)
                .stroke(
                    Color.white.opacity(0.001),
                    style: StrokeStyle(lineWidth: 30, lineCap: .round)
                )
                .contentShape(SynapsePath(from: fromPosition, to: toPosition).stroke(style: StrokeStyle(lineWidth: 30, lineCap: .round)))
                .onTapGesture { onTap() }
                .onLongPressGesture(minimumDuration: 0.5) {
                    onLongPress()
                }
            
            // Glow layer
            SynapsePath(from: fromPosition, to: toPosition)
                .stroke(
                    synapseColor.opacity(synapse.isActive ? 0.6 : (isSelected ? 0.4 : 0.15)),
                    style: StrokeStyle(
                        lineWidth: lineWidth + (isSelected ? 6 : 4),
                        lineCap: .round
                    )
                )
                .blur(radius: synapse.isActive ? 8 : (isSelected ? 6 : 4))
            
            // Main line
            SynapsePath(from: fromPosition, to: toPosition)
                .stroke(
                    (isSelected ? Color.orange : synapseColor).opacity(synapse.isActive ? 0.9 : (isSelected ? 0.8 : 0.4)),
                    style: StrokeStyle(
                        lineWidth: isSelected ? lineWidth + 1 : lineWidth,
                        lineCap: .round
                    )
                )
            
            // Dashed pattern for inhibitory synapses
            if synapse.type == .inhibitory {
                SynapsePath(from: fromPosition, to: toPosition)
                    .stroke(
                        Color.white.opacity(0.15),
                        style: StrokeStyle(
                            lineWidth: 1,
                            lineCap: .round,
                            dash: [6, 6]
                        )
                    )
            }
            
            // Arrow indicator
            ArrowHead(from: fromPosition, to: toPosition, connectionDistance: connectionDistance)
                .fill((isSelected ? Color.orange : synapseColor).opacity(synapse.isActive ? 0.9 : (isSelected ? 0.8 : 0.4)))
            
            // Type + weight label when selected
            if isSelected {
                let mid = midPoint
                VStack(spacing: 2) {
                    Text(synapse.type == .inhibitory ? "−" : "+")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                    Text(String(format: "%.1f", abs(synapse.weight)))
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                }
                .foregroundStyle(synapseColor)
                .padding(6)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .environment(\.colorScheme, .dark)
                )
                .position(mid)
                .allowsHitTesting(false)
            }
            
            // Biological Labels (shown when zoomed in)
            if isImmersionMode && canvasScale > 1.2 {
                let control = synapseControlPoint(from: fromPosition, to: toPosition)
                
                // Axon label (near start)
                let axonPos = quadBezierPoint(t: 0.2, p0: fromPosition, p1: control, p2: toPosition)
                Text("Axon")
                    .font(.system(size: 8 / canvasScale, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.horizontal, 4 / canvasScale)
                    .padding(.vertical, 2 / canvasScale)
                    .background(Capsule().fill(Color.black.opacity(0.4)))
                    .position(CGPoint(x: axonPos.x, y: axonPos.y - 12))
                    .allowsHitTesting(false)
                
                // Synapse label (middle)
                let synapsePos = quadBezierPoint(t: 0.5, p0: fromPosition, p1: control, p2: toPosition)
                Text("Synapse")
                    .font(.system(size: 9 / canvasScale, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 4 / canvasScale)
                    .padding(.vertical, 2 / canvasScale)
                    .background(Capsule().fill(Color.black.opacity(0.5)))
                    .position(CGPoint(x: synapsePos.x, y: synapsePos.y - 15))
                    .allowsHitTesting(false)
                
                // Dendrite label (near end)
                let dendritePos = quadBezierPoint(t: 0.8, p0: fromPosition, p1: control, p2: toPosition)
                Text("Dendrite")
                    .font(.system(size: 8 / canvasScale, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.horizontal, 4 / canvasScale)
                    .padding(.vertical, 2 / canvasScale)
                    .background(Capsule().fill(Color.black.opacity(0.4)))
                    .position(CGPoint(x: dendritePos.x, y: dendritePos.y - 12))
                    .allowsHitTesting(false)
            }
            
            // Traveling pulse dot when active
            if synapse.isActive {
                PulseView(from: fromPosition, to: toPosition, color: synapseColor, delay: synapse.transmissionDelay)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: synapse.isActive)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .accessibilityLabel(synapse.accessibilityDescription)
    }
    
    // MARK: - Computed Properties
    
    private var midPoint: CGPoint {
        CGPoint(
            x: (fromPosition.x + toPosition.x) / 2,
            y: (fromPosition.y + toPosition.y) / 2 - 20
        )
    }
    
    private var lineWidth: CGFloat {
        CGFloat(1.5 + abs(synapse.weight) * 1.5)
    }
    
    private var connectionDistance: CGFloat {
        let dx = toPosition.x - fromPosition.x
        let dy = toPosition.y - fromPosition.y
        return sqrt(dx * dx + dy * dy)
    }
    
    private var synapseColor: Color {
        synapse.type == .inhibitory ? AppColor.inhibitory : AppColor.excitatory
    }
}

// MARK: - Synapse Path Shape

struct SynapsePath: Shape {
    let from: CGPoint
    let to: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        let control = synapseControlPoint(from: from, to: to)
        path.addQuadCurve(to: to, control: control)
        return path
    }
}

// MARK: - Arrow Head (adapts to short synapses)

struct ArrowHead: Shape {
    let from: CGPoint
    let to: CGPoint
    let connectionDistance: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let distance = connectionDistance
        guard distance > 0 else { return path }
        
        let unitX = (to.x - from.x) / distance
        let unitY = (to.y - from.y) / distance
        
        let arrowTip = CGPoint(
            x: to.x - unitX * 26,
            y: to.y - unitY * 26
        )
        
        // Scale arrow for short connections
        let arrowSize = min(8, distance * 0.08)
        let arrowBase = CGPoint(
            x: arrowTip.x - unitX * arrowSize,
            y: arrowTip.y - unitY * arrowSize
        )
        
        let perpX = -unitY
        let perpY = unitX
        
        let left = CGPoint(
            x: arrowBase.x + perpX * arrowSize * 0.5,
            y: arrowBase.y + perpY * arrowSize * 0.5
        )
        let right = CGPoint(
            x: arrowBase.x - perpX * arrowSize * 0.5,
            y: arrowBase.y - perpY * arrowSize * 0.5
        )
        
        path.move(to: arrowTip)
        path.addLine(to: left)
        path.addLine(to: right)
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Traveling Pulse Dot

struct PulseView: View {
    let from: CGPoint
    let to: CGPoint
    let color: Color
    let delay: Double
    
    @State private var startTime: TimeInterval = 0
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate - startTime
            let t = CGFloat(time / max(0.01, delay))
            let control = synapseControlPoint(from: from, to: to)
            
            ZStack {
                ForEach(0..<5) { i in
                    let offsetT = t - CGFloat(i) * 0.06
                    if offsetT > 0 && offsetT <= 1.0 {
                        let position = quadBezierPoint(t: offsetT, p0: from, p1: control, p2: to)
                        let size: CGFloat = CGFloat(10 - i * 2)
                        let fade: Double = 1.0 - Double(offsetT) // fades into receiving neuron
                        
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.white.opacity(0.8 * fade),
                                        color.opacity(0.6 * fade),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: size / 2
                                )
                            )
                            .frame(width: size, height: size)
                            .position(position)
                    }
                }
            }
        }
        .onAppear {
            startTime = Date().timeIntervalSinceReferenceDate
        }
    }
}
