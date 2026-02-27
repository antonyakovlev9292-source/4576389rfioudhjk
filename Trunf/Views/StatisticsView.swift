import SwiftUI
import SwiftData

struct StatisticsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var capsules: [TimeCapsule]
    @Environment(\.dismiss) private var dismiss

    private var totalCapsules: Int { capsules.count }
    private var openedCapsules: Int { capsules.filter { $0.isOpened }.count }
    private var lockedCapsules: Int { capsules.filter { !$0.isUnlocked }.count }
    private var readyToOpen: Int { capsules.filter { $0.isUnlocked && !$0.isOpened }.count }
    private var totalPhotos: Int { capsules.reduce(0) { $0 + $1.photos.count } }
    private var totalVideos: Int { capsules.reduce(0) { $0 + $1.videos.count } }

    private var averageWaitDays: Int {
        let openedWithDates = capsules.filter { $0.isOpened && $0.openedAt != nil }
        guard !openedWithDates.isEmpty else { return 0 }
        let totalDays = openedWithDates.reduce(0) { result, capsule in
            let days = Calendar.current.dateComponents([.day], from: capsule.createdAt, to: capsule.openedAt!).day ?? 0
            return result + days
        }
        return totalDays / openedWithDates.count
    }

    private var longestWait: Int {
        capsules.filter { $0.isOpened && $0.openedAt != nil }.map { capsule in
            Calendar.current.dateComponents([.day], from: capsule.createdAt, to: capsule.openedAt!).day ?? 0
        }.max() ?? 0
    }

    private var moodDistribution: [(CapsuleMood, Int)] {
        var counts: [CapsuleMood: Int] = [:]
        for capsule in capsules {
            counts[capsule.mood, default: 0] += 1
        }
        return CapsuleMood.allCases.map { ($0, counts[$0] ?? 0) }.filter { $0.1 > 0 }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        StatCard(
                            title: "Total Capsules",
                            value: "\(totalCapsules)",
                            icon: "shippingbox.fill",
                            color: .purple
                        )

                        StatCard(
                            title: "Opened",
                            value: "\(openedCapsules)",
                            icon: "envelope.open.fill",
                            color: .green
                        )

                        StatCard(
                            title: "Waiting",
                            value: "\(lockedCapsules)",
                            icon: "lock.fill",
                            color: .orange
                        )

                        StatCard(
                            title: "Ready",
                            value: "\(readyToOpen)",
                            icon: "sparkles",
                            color: .pink
                        )
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Media")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 16) {
                            MediaStatCard(
                                title: "Photos",
                                value: totalPhotos,
                                icon: "photo.fill",
                                color: .blue
                            )

                            MediaStatCard(
                                title: "Videos",
                                value: totalVideos,
                                icon: "video.fill",
                                color: .red
                            )
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Time")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 16) {
                            TimeStatCard(
                                title: "Average Wait",
                                days: averageWaitDays,
                                icon: "clock.fill"
                            )

                            TimeStatCard(
                                title: "Longest Wait",
                                days: longestWait,
                                icon: "trophy.fill"
                            )
                        }
                    }

                    if !moodDistribution.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Moods")
                                .font(.headline)
                                .foregroundStyle(.secondary)

                            VStack(spacing: 12) {
                                ForEach(moodDistribution, id: \.0) { mood, count in
                                    MoodBar(mood: mood, count: count, total: totalCapsules)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }

                    if totalCapsules == 0 {
                        VStack(spacing: 16) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.system(size: 60))
                                .foregroundStyle(.secondary)

                            Text("No Statistics Yet")
                                .font(.title2)
                                .fontWeight(.semibold)

                            Text("Create your first capsule to start tracking your memories")
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.vertical, 60)
                    }
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Spacer()
            }

            Text(value)
                .font(.system(size: 36, weight: .bold, design: .rounded))

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct MediaStatCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)

                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(value)")
                    .font(.title2)
                    .fontWeight(.bold)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct TimeStatCard: View {
    let title: String
    let days: Int
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.orange)

            Text("\(days)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
            + Text(" days")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct MoodBar: View {
    let mood: CapsuleMood
    let count: Int
    let total: Int

    private var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(count) / Double(total)
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(mood.emoji)
                .font(.title2)

            VStack(alignment: .leading, spacing: 4) {
                Text(mood.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemGray4))
                            .frame(height: 8)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.accentColor)
                            .frame(width: geometry.size.width * percentage, height: 8)
                    }
                }
                .frame(height: 8)
            }

            Text("\(count)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    StatisticsView()
        .modelContainer(for: TimeCapsule.self, inMemory: true)
}
