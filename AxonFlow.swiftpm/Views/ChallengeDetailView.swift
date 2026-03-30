import SwiftUI

@available(iOS 17.0, *)
struct ChallengeDetailView: View {
    let challenge: Challenge
    let challengeColor: Color
    let challengeIcon: String
    let onStart: () -> Void
    let onClose: () -> Void
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }
            
            VStack(spacing: 0) {
                // Header Image/Icon
                ZStack {
                    challengeColor.opacity(0.15)
                        .frame(height: 120)
                    
                    Image(systemName: challengeIcon)
                        .font(.system(size: 48, weight: .regular))
                        .foregroundStyle(challengeColor)
                    
                    VStack {
                        HStack {
                            Spacer()
                            Button(action: onClose) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white.opacity(0.6))
                                    .padding(16)
                            }
                        }
                        Spacer()
                    }
                }
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Title & Description
                        VStack(alignment: .center, spacing: 8) {
                            Text(challenge.title)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                            
                            Text(challenge.description)
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .foregroundStyle(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 8)
                        
                        // Detail Sections
                        VStack(alignment: .leading, spacing: 20) {
                            detailSection(
                                icon: "book.fill",
                                title: "Biological Context",
                                text: challenge.biologicalUse,
                                color: Color.blue
                            )
                            
                            detailSection(
                                icon: "hammer.fill",
                                title: "How to Complete",
                                text: challenge.howToMake,
                                color: Color.orange
                            )
                            
                            detailSection(
                                icon: "sparkles",
                                title: "What Happens",
                                text: challenge.whatHappens,
                                color: Color.green
                            )
                        }
                    }
                    .padding(24)
                }
                
                // Action Buttons
                VStack {
                    Button(action: onStart) {
                        Text("Start Challenge")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(challengeColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(24)
                .background(Color(red: 0.1, green: 0.1, blue: 0.15))
            }
            .background(Color(red: 0.1, green: 0.1, blue: 0.15))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
            .padding(32)
            .frame(maxWidth: 500)
        }
    }
    
    private func detailSection(icon: String, title: String, text: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                
                Text(text)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
