import SwiftUI

@available(iOS 17.0, *)
struct BioModeTipModal: View {
    @Bindable var viewModel: BrainViewModel
    
    var body: some View {
        ZStack {
            // Backdrop
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }
            
            // Modal content
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("🧠 Biological View")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Button(action: dismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
                
                // Visual Indicator
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.3))
                        .frame(height: 100)
                    
                    HStack(spacing: 20) {
                        // Before
                        VStack(spacing: 8) {
                            Circle()
                                .fill(AppColor.neuronCyan)
                                .frame(width: 40, height: 40)
                            Text("Standard")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.white.opacity(0.5))
                        
                        // After
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [1, 2, 1, 4]))
                                    .foregroundStyle(Color.white.opacity(0.3))
                                    .frame(width: 44, height: 44)
                                    .rotationEffect(.degrees(10))
                                
                                Circle()
                                    .fill(AppColor.neuronCyan.opacity(0.8))
                                    .frame(width: 40, height: 40)
                            }
                            Text("Biological")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(AppColor.accentGreen)
                        }
                    }
                }
                
                // Explanation
                VStack(alignment: .leading, spacing: 12) {
                    Text("You've enabled Biological View!")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Text("This mode transforms the simplified network into a more realistic representation using biological terminology.")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Terminology changes
                VStack(spacing: 0) {
                    terminologyRow(old: "Neuron Body", new: "Soma")
                    Divider().overlay(Color.white.opacity(0.1))
                    terminologyRow(old: "Connection", new: "Axon / Synapse / Dendrite")
                    Divider().overlay(Color.white.opacity(0.1))
                    terminologyRow(old: "Firing", new: "Action Potential")
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
                
                // Button
                Button(action: dismiss) {
                    Text("Explore")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppColor.accentGreen)
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .frame(maxWidth: 400)
            .shadow(color: .black.opacity(0.5), radius: 30, y: 15)
        }
    }
    
    private func terminologyRow(old: String, new: String) -> some View {
        HStack {
            Text(old)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
            Spacer()
            Image(systemName: "arrow.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.3))
            Spacer()
            Text(new)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    private func dismiss() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            viewModel.showBioModeTipModal = false
        }
    }
}
