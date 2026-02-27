import SwiftUI
import SwiftData

struct MemoriesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var capsules: [TimeCapsule]
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCapsule: TimeCapsule?

    private var memoriesThisDay: [Memory] {
        let calendar = Calendar.current
        let today = Date()

        return capsules.compactMap { capsule in
            let createdComponents = calendar.dateComponents([.month, .day], from: capsule.createdAt)
            let todayComponents = calendar.dateComponents([.month, .day], from: today)

            if createdComponents.month == todayComponents.month &&
               createdComponents.day == todayComponents.day &&
               !calendar.isDate(capsule.createdAt, inSameDayAs: today) {
                let years = calendar.dateComponents([.year], from: capsule.createdAt, to: today).year ?? 0
                return Memory(capsule: capsule, type: .created, yearsAgo: years)
            }

            if let openedAt = capsule.openedAt {
                let openedComponents = calendar.dateComponents([.month, .day], from: openedAt)
                if openedComponents.month == todayComponents.month &&
                   openedComponents.day == todayComponents.day &&
                   !calendar.isDate(openedAt, inSameDayAs: today) {
                    let years = calendar.dateComponents([.year], from: openedAt, to: today).year ?? 0
                    return Memory(capsule: capsule, type: .opened, yearsAgo: years)
                }
            }

            return nil
        }.sorted { $0.yearsAgo > $1.yearsAgo }
    }

    private var recentlyOpened: [TimeCapsule] {
        capsules
            .filter { $0.isOpened }
            .sorted { ($0.openedAt ?? Date.distantPast) > ($1.openedAt ?? Date.distantPast) }
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if !memoriesThisDay.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(.orange)
                                Text("On This Day")
                                    .font(.headline)
                            }

                            ForEach(memoriesThisDay, id: \.capsule.id) { memory in
                                MemoryCard(memory: memory)
                                    .onTapGesture {
                                        selectedCapsule = memory.capsule
                                    }
                            }
                        }
                    }

                    if !recentlyOpened.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "clock.arrow.circlepath")
                                    .foregroundStyle(.blue)
                                Text("Recently Opened")
                                    .font(.headline)
                            }

                            ForEach(recentlyOpened, id: \.id) { capsule in
                                RecentCapsuleRow(capsule: capsule)
                                    .onTapGesture {
                                        selectedCapsule = capsule
                                    }
                            }
                        }
                    }

                    if memoriesThisDay.isEmpty && recentlyOpened.isEmpty {
                        VStack(spacing: 20) {
                            Spacer()

                            ZStack {
                                Circle()
                                    .fill(Color.purple.opacity(0.1))
                                    .frame(width: 120, height: 120)

                                Image(systemName: "memories")
                                    .font(.system(size: 50))
                                    .foregroundStyle(.purple)
                            }

                            Text("No Memories Yet")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text("Your opened capsules and\nanniversaries will appear here")
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)

                            Spacer()
                        }
                        .padding(.vertical, 60)
                    }
                }
                .padding()
            }
            .navigationTitle("Memories")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(item: $selectedCapsule) { capsule in
                CapsuleDetailView(capsule: capsule)
            }
        }
    }
}

struct Memory {
    let capsule: TimeCapsule
    let type: MemoryType
    let yearsAgo: Int

    enum MemoryType {
        case created
        case opened
    }
}

struct MemoryCard: View {
    let memory: Memory

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: memory.capsule.coverColor.gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)

                Text(memory.capsule.mood.emoji)
                    .font(.title)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(memory.capsule.title)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Image(systemName: memory.type == .created ? "plus.circle.fill" : "envelope.open.fill")
                        .font(.caption)

                    Text(memory.type == .created ? "Created" : "Opened")
                        .font(.caption)

                    Text("\(memory.yearsAgo) \(memory.yearsAgo == 1 ? "year" : "years") ago")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(memory.type == .created ? .blue : .green)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(
            LinearGradient(
                colors: [memory.capsule.coverColor.gradientColors.first?.opacity(0.1) ?? .clear, .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }
}

struct RecentCapsuleRow: View {
    let capsule: TimeCapsule

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: capsule.coverColor.gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)

                Text(capsule.mood.emoji)
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(capsule.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)

                if let openedAt = capsule.openedAt {
                    Text("Opened \(openedAt.formatted(.relative(presentation: .named)))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    MemoriesView()
        .modelContainer(for: TimeCapsule.self, inMemory: true)
}
