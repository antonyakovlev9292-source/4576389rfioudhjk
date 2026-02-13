import SwiftUI

struct LockScreenView: View {
    @Binding var isUnlocked: Bool
    @State private var isAuthenticating = false
    @State private var showError = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(.white.opacity(0.15))
                        .frame(width: 160, height: 160)

                    Circle()
                        .fill(.white.opacity(0.1))
                        .frame(width: 200, height: 200)

                    Image(systemName: "lock.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.white)
                }

                VStack(spacing: 12) {
                    Text("Time Capsule")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text("Unlock to access your capsules")
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Spacer()

                Button(action: authenticate) {
                    HStack(spacing: 12) {
                        if isAuthenticating {
                            ProgressView()
                                .tint(.purple)
                        } else {
                            Image(systemName: BiometricAuthManager.shared.biometricIcon)
                            Text("Unlock with \(BiometricAuthManager.shared.biometricName)")
                        }
                    }
                    .font(.headline)
                    .foregroundStyle(.purple)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(isAuthenticating)
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            authenticate()
        }
        .alert("Authentication Failed", isPresented: $showError) {
            Button("Try Again") {
                authenticate()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Please try again to unlock your capsules.")
        }
    }

    private func authenticate() {
        isAuthenticating = true

        Task {
            let success = await BiometricAuthManager.shared.authenticate()

            await MainActor.run {
                isAuthenticating = false
                if success {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        isUnlocked = true
                    }
                } else {
                    showError = true
                }
            }
        }
    }
}

#Preview {
    LockScreenView(isUnlocked: .constant(false))
}
