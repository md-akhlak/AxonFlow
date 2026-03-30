import SwiftUI

@available(iOS 17.0, *)
struct ChallengeListView: View {
    @Bindable var viewModel: BrainViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedChallenge: Challenge?
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 0.02, green: 0.02, blue: 0.08),
                        Color(red: 0.05, green: 0.02, blue: 0.15)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Header description
                        Text("Test your understanding of neural circuits by completing these challenges!")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        
                        ForEach(Challenge.allChallenges) { challenge in
                            challengeCard(challenge)
                        }
                    }
                    .padding(20)
                }
                
                if let challenge = selectedChallenge {
                    ChallengeDetailView(
                        challenge: challenge,
                        challengeColor: challengeColor(for: challenge.objective),
                        challengeIcon: challengeIcon(for: challenge.objective),
                        onStart: {
                            viewModel.startChallenge(challenge)
                            withAnimation { selectedChallenge = nil }
                            dismiss()
                        },
                        onClose: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                selectedChallenge = nil
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .zIndex(1)
                }
            }
            .navigationTitle("Challenges")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func challengeCard(_ challenge: Challenge) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedChallenge = challenge
            }
        } label: {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(challengeColor(for: challenge.objective).opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: challengeIcon(for: challenge.objective))
                        .font(.system(size: 22))
                        .foregroundStyle(challengeColor(for: challenge.objective))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Text(challenge.description)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                
                Spacer()
                
                if viewModel.completedChallengeIDs.contains(challenge.id) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.green)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.3))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                challengeColor(for: challenge.objective).opacity(0.2),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private func challengeIcon(for objective: ChallengeObjective) -> String {
        switch objective {
        case .fireAllNeurons: return "bolt.fill"
        case .createChain: return "link"
        case .stopSignal: return "hand.raised.fill"
        case .buildHub: return "point.3.connected.trianglepath.dotted"
        case .convergence: return "arrow.triangle.merge"
        case .synapticStrengthening: return "brain.head.profile"
        case .oscillationLoop: return "arrow.3.trianglepath"
        case .plasticityDecay: return "hourglass"
        case .signalSpeedOptimization: return "hare.fill"
        case .neuralEfficiency: return "leaf.fill"
        }
    }
    
    private func challengeColor(for objective: ChallengeObjective) -> Color {
        switch objective {
        case .fireAllNeurons: return Color(red: 1.0, green: 0.7, blue: 0.2)
        case .createChain: return Color(red: 0.3, green: 0.8, blue: 1.0)
        case .stopSignal: return Color(red: 1.0, green: 0.4, blue: 0.4)
        case .buildHub: return Color(red: 0.6, green: 0.4, blue: 1.0)
        case .convergence: return Color(red: 0.3, green: 0.9, blue: 0.6)
        case .synapticStrengthening: return Color(red: 1.0, green: 0.3, blue: 0.6)
        case .oscillationLoop: return Color(red: 0.3, green: 0.7, blue: 1.0)
        case .plasticityDecay: return Color(red: 0.8, green: 0.6, blue: 0.3)
        case .signalSpeedOptimization: return Color(red: 0.9, green: 0.8, blue: 0.2)
        case .neuralEfficiency: return Color(red: 0.4, green: 0.9, blue: 0.4)
        }
    }
}
