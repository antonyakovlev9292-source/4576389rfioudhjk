import SwiftUI

struct EmptyStateView: View {
    let onCreateTap: () -> Void

    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: Color(hex: "#667eea").opacity(0.4), radius: 20, x: 0, y: 10)
                    .scaleEffect(isAnimating ? 1.05 : 1.0)

                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(isAnimating ? 5 : -5))
            }
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isAnimating)

            VStack(spacing: 12) {
                Text("No Capsules Yet")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Create your first time capsule\nand send a message to the future")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: onCreateTap) {
                Label("Create Capsule", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: Color(hex: "#667eea").opacity(0.4), radius: 10, x: 0, y: 5)
            }

            Spacer()
        }
        .padding()
        .onAppear {
            isAnimating = true
        }
    }
}

#Preview {
    EmptyStateView(onCreateTap: {})
}
