import SwiftUI

// MARK: - Neural Web Background

struct NeuralWebBackground: View {
    let nodeCount: Int
    let connectionDistance: CGFloat
    
    init(nodeCount: Int = 45, connectionDistance: CGFloat = 160) {
        self.nodeCount = nodeCount
        self.connectionDistance = connectionDistance
    }
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { context, size in
                let realTime = timeline.date.timeIntervalSinceReferenceDate
                let slowTime = realTime * 0.1 // slow drift
                
                // 1. Calculate all positions for current frame
                var points: [(CGPoint, Double)] = []
                for i in 0..<nodeCount {
                    let seed = Double(i)
                    // pseudo-random drifting using sin/cos combinations
                    let xOffset = sin(slowTime * 0.8 + seed * 1.5) * 120
                    let yOffset = cos(slowTime * 0.6 + seed * 2.1) * 120
                    
                    let baseX = fmod(seed * 437.5, size.width * 1.2) - size.width * 0.1
                    let baseY = fmod(seed * 397.3, size.height * 1.2) - size.height * 0.1
                    
                    let x = baseX + xOffset
                    let y = baseY + yOffset
                    
                    points.append((CGPoint(x: x, y: y), seed))
                }
                
                // 2. Draw connections (synapses) and signals
                for i in 0..<points.count {
                    for j in (i+1)..<points.count {
                        let p1 = points[i].0
                        let p2 = points[j].0
                        let dist = hypot(p1.x - p2.x, p1.y - p2.y)
                        
                        if dist < connectionDistance {
                            let opacity = 1.0 - (dist / connectionDistance)
                            let lineOpacity = opacity * 0.35
                            
                            var path = Path()
                            path.move(to: p1)
                            path.addLine(to: p2)
                            context.stroke(
                                path,
                                with: .color(AppColor.neuronBlue.opacity(lineOpacity)),
                                style: StrokeStyle(lineWidth: 1.5)
                            )
                            
                            // Occasional firing pulse travelling between connected background neurons
                            let combinedSeed = points[i].1 + points[j].1 * 3.1
                            let pulseInterval: Double = 4.0 + fmod(combinedSeed, 6.0)
                            let timeOffset = realTime * 1.2 + combinedSeed
                            let cycle = fmod(timeOffset, pulseInterval)
                            
                            if cycle < 1.0 { // active pulse travelling
                                // Smooth easing for the pulse
                                let progress = cycle // 0.0 to 1.0
                                let pulseX = p1.x + (p2.x - p1.x) * progress
                                let pulseY = p1.y + (p2.y - p1.y) * progress
                                
                                // Pulse fade in and out at ends
                                let alphaFade: Double
                                if progress < 0.2 { alphaFade = progress / 0.2 }
                                else if progress > 0.8 { alphaFade = (1.0 - progress) / 0.2 }
                                else { alphaFade = 1.0 }
                                
                                let pulseRadius: CGFloat = 2.0
                                let pulseRect = CGRect(x: pulseX - pulseRadius, y: pulseY - pulseRadius, width: pulseRadius * 2, height: pulseRadius * 2)
                                
                                context.fill(
                                    Path(ellipseIn: pulseRect),
                                    with: .color(AppColor.glowCyan.opacity(opacity * alphaFade))
                                )
                                
                                let glowRadius = pulseRadius * 5
                                let glowRect = CGRect(x: pulseX - glowRadius, y: pulseY - glowRadius, width: glowRadius * 2, height: glowRadius * 2)
                                context.fill(
                                    Path(ellipseIn: glowRect),
                                    with: .color(AppColor.neuronCyan.opacity(opacity * 0.4 * alphaFade))
                                )
                            }
                        }
                    }
                }
                
                // 3. Draw nodes (neurons/somas)
                for (point, seed) in points {
                    // subtle pulse
                    let pulse = sin(realTime * 1.0 + seed) * 0.5 + 0.5
                    let radius: CGFloat = 2.5 + CGFloat(pulse * 1.5)
                    let nodeOpacity = 0.3 + pulse * 0.5
                    
                    let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
                    
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(AppColor.neuronBlue.opacity(nodeOpacity))
                    )
                    
                    // optional glow
                    let glowRadius = radius * 3
                    let glowRect = CGRect(x: point.x - glowRadius, y: point.y - glowRadius, width: glowRadius * 2, height: glowRadius * 2)
                    context.fill(
                        Path(ellipseIn: glowRect),
                        with: .color(AppColor.neuronCyan.opacity(nodeOpacity * 0.5))
                    )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Combined Animated Background

struct AnimatedGradientBackground: View {
    var body: some View {
        ZStack {
            AppColor.backgroundGradient
                .ignoresSafeArea()
            
            NeuralWebBackground()
        }
    }
}
