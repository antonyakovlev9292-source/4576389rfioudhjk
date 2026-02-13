import SwiftUI
import SwiftData

struct CapsuleDetailView: View {
    @Bindable var capsule: TimeCapsule
    @Environment(\.dismiss) private var dismiss

    @State private var showOpenAnimation = false
    @State private var showContent = false
    @State private var confettiTrigger = 0

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: capsule.coverColor.gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if capsule.isOpened || showContent {
                    OpenedCapsuleContent(capsule: capsule)
                        .transition(.opacity.combined(with: .scale))
                } else if capsule.isUnlocked {
                    ReadyToOpenView(onOpen: openCapsule)
                } else {
                    LockedCapsuleView(capsule: capsule)
                }

                if showOpenAnimation {
                    ConfettiView()
                        .ignoresSafeArea()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                    }
                }

                if capsule.isOpened {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: shareText) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3)
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
        }
    }

    private var shareText: String {
        """
        Time Capsule "\(capsule.title)"
        Created: \(capsule.createdAt.formatted(date: .long, time: .omitted))
        Opened: \(capsule.openedAt?.formatted(date: .long, time: .omitted) ?? "")

        \(capsule.message)
        """
    }

    private func openCapsule() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showOpenAnimation = true
        }

        capsule.isOpened = true
        capsule.openedAt = Date()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeInOut(duration: 0.5)) {
                showContent = true
                showOpenAnimation = false
            }
        }
    }
}

struct LockedCapsuleView: View {
    let capsule: TimeCapsule

    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.white.opacity(0.15))
                    .frame(width: 160, height: 160)

                Circle()
                    .fill(.white.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)

                Image(systemName: "lock.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.white)
            }
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isAnimating)

            VStack(spacing: 16) {
                Text(capsule.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text("This capsule is still locked")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
            }

            VStack(spacing: 8) {
                Text("Opens in")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))

                Text(capsule.timeRemaining)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 40)
            .background(.white.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 20))

            Text("Created \(capsule.createdAt.formatted(date: .long, time: .omitted))")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))

            Spacer()
        }
        .padding()
        .onAppear {
            isAnimating = true
        }
    }
}

struct ReadyToOpenView: View {
    let onOpen: () -> Void

    @State private var isAnimating = false
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.white.opacity(0.2))
                    .frame(width: 200, height: 200)
                    .scaleEffect(isPulsing ? 1.2 : 1.0)
                    .opacity(isPulsing ? 0 : 1)

                Circle()
                    .fill(.white.opacity(0.15))
                    .frame(width: 160, height: 160)

                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(isAnimating ? 5 : -5))
            }
            .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isAnimating)
            .animation(.easeOut(duration: 1.5).repeatForever(autoreverses: false), value: isPulsing)

            VStack(spacing: 16) {
                Text("Capsule Ready!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Text("The time has come to open your message from the past")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }

            Button(action: onOpen) {
                HStack(spacing: 12) {
                    Image(systemName: "lock.open.fill")
                    Text("Open Capsule")
                }
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .padding(.horizontal, 40)
                .padding(.vertical, 18)
                .background(.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.2), radius: 20, y: 10)
            }
            .scaleEffect(isPulsing ? 1.05 : 1.0)

            Spacer()
        }
        .padding()
        .onAppear {
            isAnimating = true
            isPulsing = true
        }
    }
}

struct OpenedCapsuleContent: View {
    let capsule: TimeCapsule

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Text(capsule.mood.emoji)
                        .font(.system(size: 60))

                    Text(capsule.title)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 16) {
                        Label(
                            capsule.createdAt.formatted(date: .abbreviated, time: .omitted),
                            systemImage: "calendar"
                        )

                        if let openedAt = capsule.openedAt {
                            Label(
                                openedAt.formatted(date: .abbreviated, time: .omitted),
                                systemImage: "envelope.open"
                            )
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.top, 40)

                if !capsule.message.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Message", systemImage: "text.quote")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))

                        Text(capsule.message)
                            .font(.body)
                            .foregroundStyle(.white)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)
                }

                if !capsule.photos.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Photos", systemImage: "photo.stack")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(capsule.photos, id: \.id) { photo in
                                    if let uiImage = UIImage(data: photo.imageData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 200, height: 200)
                                            .clipShape(RoundedRectangle(cornerRadius: 16))
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }

                VStack(spacing: 8) {
                    let days = Calendar.current.dateComponents([.day], from: capsule.createdAt, to: capsule.openedAt ?? Date()).day ?? 0

                    Text("Time Travel")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))

                    Text("\(days) \(days == 1 ? "day" : "days")")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                Spacer(minLength: 100)
            }
        }
    }
}

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .opacity(particle.opacity)
                }
            }
            .onAppear {
                createParticles(in: geometry.size)
                animateParticles(in: geometry.size)
            }
        }
    }

    private func createParticles(in size: CGSize) {
        let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]
        particles = (0..<50).map { _ in
            ConfettiParticle(
                position: CGPoint(x: CGFloat.random(in: 0...size.width), y: -20),
                color: colors.randomElement() ?? .white,
                size: CGFloat.random(in: 5...15),
                opacity: 1.0
            )
        }
    }

    private func animateParticles(in size: CGSize) {
        for i in particles.indices {
            let delay = Double.random(in: 0...0.5)
            let duration = Double.random(in: 1.5...3.0)

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeIn(duration: duration)) {
                    particles[i].position = CGPoint(
                        x: particles[i].position.x + CGFloat.random(in: -50...50),
                        y: size.height + 20
                    )
                    particles[i].opacity = 0
                }
            }
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    let color: Color
    let size: CGFloat
    var opacity: Double
}

#Preview("Locked") {
    let container = try! ModelContainer(for: TimeCapsule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return CapsuleDetailView(capsule: TimeCapsule(
        title: "My Message to the Future",
        message: "Hello from the past! I hope you achieved everything you dreamed of.",
        unlockDate: Date().addingTimeInterval(86400 * 30),
        mood: .hopeful,
        coverColor: .purple
    ))
    .modelContainer(container)
}

#Preview("Ready to Open") {
    let container = try! ModelContainer(for: TimeCapsule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return CapsuleDetailView(capsule: TimeCapsule(
        title: "New Year Plans",
        message: "This was written a year ago!",
        unlockDate: Date().addingTimeInterval(-100),
        mood: .excited,
        coverColor: .orange
    ))
    .modelContainer(container)
}
