import SwiftUI

struct CapsuleCardView: View {
    let capsule: TimeCapsule
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: capsule.coverColor.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: capsule.coverColor.gradientColors.first?.opacity(0.4) ?? .clear, radius: 15, x: 0, y: 10)

            if !capsule.isUnlocked && !capsule.isOpened {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .opacity(0.3)
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(capsule.mood.emoji)
                        .font(.system(size: 32))

                    Spacer()

                    if capsule.isOpened {
                        Image(systemName: "envelope.open.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.9))
                    } else if capsule.isUnlocked {
                        Image(systemName: "lock.open.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.9))
                            .symbolEffect(.pulse, options: .repeating)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }

                Spacer()

                Text(capsule.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(2)

                HStack {
                    if capsule.isOpened {
                        Label("Opened", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                    } else {
                        Image(systemName: "clock.fill")
                            .font(.subheadline)
                        Text(capsule.timeRemaining)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }

                    Spacer()

                    if capsule.photos.count > 0 {
                        Label("\(capsule.photos.count)", systemImage: "photo.fill")
                            .font(.caption)
                    }
                }
                .foregroundStyle(.white.opacity(0.85))
            }
            .padding(20)
        }
        .frame(height: 180)
    }
}

extension CapsuleColor {
    var gradientColors: [Color] {
        gradient.map { Color(hex: $0) }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        CapsuleCardView(capsule: TimeCapsule(
            title: "My Message to the Future",
            message: "Hello from the past!",
            unlockDate: Date().addingTimeInterval(86400 * 365),
            mood: .hopeful,
            coverColor: .purple
        ))

        CapsuleCardView(capsule: TimeCapsule(
            title: "New Year 2025",
            message: "Goals for the year",
            unlockDate: Date().addingTimeInterval(-100),
            mood: .excited,
            coverColor: .orange
        ))
    }
    .padding()
}
