import WidgetKit
import SwiftUI
import SwiftData

// MARK: - Widget Entry
struct CapsuleEntry: TimelineEntry {
    let date: Date
    let capsule: CapsuleWidgetData?
    let configuration: ConfigurationAppIntent
}

struct CapsuleWidgetData {
    let title: String
    let unlockDate: Date
    let mood: String
    let colorGradient: [Color]
    let isUnlocked: Bool
    let daysRemaining: Int
}

// MARK: - Timeline Provider
struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CapsuleEntry {
        CapsuleEntry(
            date: Date(),
            capsule: CapsuleWidgetData(
                title: "My Time Capsule",
                unlockDate: Date().addingTimeInterval(86400 * 30),
                mood: "✨",
                colorGradient: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                isUnlocked: false,
                daysRemaining: 30
            ),
            configuration: ConfigurationAppIntent()
        )
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> CapsuleEntry {
        await getEntry(for: configuration)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<CapsuleEntry> {
        let entry = await getEntry(for: configuration)

        // Update every hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }

    private func getEntry(for configuration: ConfigurationAppIntent) async -> CapsuleEntry {
        // In a real implementation, you would fetch from shared container
        // For now, return placeholder
        return CapsuleEntry(
            date: Date(),
            capsule: CapsuleWidgetData(
                title: "Next Capsule",
                unlockDate: Date().addingTimeInterval(86400 * 15),
                mood: "✨",
                colorGradient: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                isUnlocked: false,
                daysRemaining: 15
            ),
            configuration: configuration
        )
    }
}

// MARK: - Configuration Intent
struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "Time Capsule" }
    static var description: IntentDescription { "Shows your next time capsule countdown" }
}

// MARK: - Widget Views
struct TrunfWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: CapsuleEntry

    var body: some View {
        if let capsule = entry.capsule {
            ZStack {
                LinearGradient(
                    colors: capsule.colorGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(capsule.mood)
                            .font(.title)
                        Spacer()
                        if capsule.isUnlocked {
                            Image(systemName: "lock.open.fill")
                                .foregroundStyle(.white.opacity(0.8))
                        } else {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }

                    Spacer()

                    Text(capsule.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(2)

                    if capsule.isUnlocked {
                        Text("Ready!")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white.opacity(0.9))
                    } else {
                        Text("\(capsule.daysRemaining) days")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
                }
                .padding()
            }
        } else {
            EmptyWidgetView()
        }
    }
}

struct MediumWidgetView: View {
    let entry: CapsuleEntry

    var body: some View {
        if let capsule = entry.capsule {
            ZStack {
                LinearGradient(
                    colors: capsule.colorGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                HStack(spacing: 20) {
                    // Left side - countdown
                    VStack(alignment: .leading, spacing: 8) {
                        Text(capsule.mood)
                            .font(.largeTitle)

                        Text(capsule.title)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        Spacer()

                        if capsule.isUnlocked {
                            Label("Ready to open!", systemImage: "sparkles")
                                .font(.subheadline)
                                .foregroundStyle(.white)
                        } else {
                            Text("Opens in")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))

                            Text("\(capsule.daysRemaining) days")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                    }

                    Spacer()

                    // Right side - progress ring
                    ZStack {
                        Circle()
                            .stroke(.white.opacity(0.3), lineWidth: 8)

                        Circle()
                            .trim(from: 0, to: 0.7)
                            .stroke(.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .rotationEffect(.degrees(-90))

                        VStack(spacing: 2) {
                            Image(systemName: capsule.isUnlocked ? "lock.open.fill" : "lock.fill")
                                .font(.title2)
                            Text("70%")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(.white)
                    }
                    .frame(width: 80, height: 80)
                }
                .padding()
            }
        } else {
            EmptyWidgetView()
        }
    }
}

struct LargeWidgetView: View {
    let entry: CapsuleEntry

    var body: some View {
        if let capsule = entry.capsule {
            ZStack {
                LinearGradient(
                    colors: capsule.colorGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Text(capsule.mood)
                            .font(.largeTitle)

                        VStack(alignment: .leading) {
                            Text(capsule.title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)

                            Text("Time Capsule")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.8))
                        }

                        Spacer()

                        Image(systemName: capsule.isUnlocked ? "lock.open.fill" : "lock.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    Spacer()

                    // Countdown
                    if capsule.isUnlocked {
                        VStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 50))

                            Text("Ready to Open!")
                                .font(.title)
                                .fontWeight(.bold)

                            Text("Tap to reveal your memories")
                                .font(.subheadline)
                                .opacity(0.8)
                        }
                        .foregroundStyle(.white)
                    } else {
                        VStack(spacing: 8) {
                            Text("\(capsule.daysRemaining)")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)

                            Text("days remaining")
                                .font(.title3)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }

                    Spacer()

                    // Footer
                    HStack {
                        Image(systemName: "calendar")
                        Text("Opens \(capsule.unlockDate.formatted(date: .abbreviated, time: .omitted))")
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                }
                .padding()
            }
        } else {
            EmptyWidgetView()
        }
    }
}

struct EmptyWidgetView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 12) {
                Image(systemName: "shippingbox")
                    .font(.largeTitle)

                Text("No Capsules")
                    .font(.headline)

                Text("Create your first capsule")
                    .font(.caption)
                    .opacity(0.8)
            }
            .foregroundStyle(.white)
        }
    }
}

// MARK: - Color Extension for Widget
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

// MARK: - Widget Definition
struct TrunfWidget: Widget {
    let kind: String = "TrunfWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            TrunfWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Time Capsule")
        .description("Track your next capsule countdown")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Widget Bundle
@main
struct TrunfWidgetBundle: WidgetBundle {
    var body: some Widget {
        TrunfWidget()
    }
}

#Preview(as: .systemSmall) {
    TrunfWidget()
} timeline: {
    CapsuleEntry(
        date: .now,
        capsule: CapsuleWidgetData(
            title: "My Birthday",
            unlockDate: Date().addingTimeInterval(86400 * 30),
            mood: "🎉",
            colorGradient: [Color(hex: "#fa709a"), Color(hex: "#fee140")],
            isUnlocked: false,
            daysRemaining: 30
        ),
        configuration: ConfigurationAppIntent()
    )
}

#Preview(as: .systemMedium) {
    TrunfWidget()
} timeline: {
    CapsuleEntry(
        date: .now,
        capsule: CapsuleWidgetData(
            title: "New Year Resolutions",
            unlockDate: Date().addingTimeInterval(86400 * 15),
            mood: "✨",
            colorGradient: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
            isUnlocked: false,
            daysRemaining: 15
        ),
        configuration: ConfigurationAppIntent()
    )
}
