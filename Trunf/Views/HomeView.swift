import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimeCapsule.unlockDate) private var capsules: [TimeCapsule]
    @Query private var userSettings: [UserSettings]

    @State private var showingCreateSheet = false
    @State private var selectedCapsule: TimeCapsule?
    @State private var searchText = ""
    @State private var showingStatistics = false
    @State private var showingCalendar = false
    @State private var showingMemories = false
    @State private var showSecretCapsules = false

    private var settings: UserSettings? {
        userSettings.first
    }

    private var filteredCapsules: [TimeCapsule] {
        var result = capsules

        if !showSecretCapsules {
            result = result.filter { !$0.isSecret }
        }

        if !searchText.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }

        return result
    }

    private var unlockedCapsules: [TimeCapsule] {
        filteredCapsules.filter { $0.isUnlocked && !$0.isOpened }
    }

    private var lockedCapsules: [TimeCapsule] {
        filteredCapsules.filter { !$0.isUnlocked }
    }

    private var openedCapsules: [TimeCapsule] {
        filteredCapsules.filter { $0.isOpened }
    }

    private var hasMemoriesToday: Bool {
        let calendar = Calendar.current
        let today = Date()

        return capsules.contains { capsule in
            let createdComponents = calendar.dateComponents([.month, .day], from: capsule.createdAt)
            let todayComponents = calendar.dateComponents([.month, .day], from: today)

            return createdComponents.month == todayComponents.month &&
                   createdComponents.day == todayComponents.day &&
                   !calendar.isDate(capsule.createdAt, inSameDayAs: today)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if capsules.isEmpty {
                    EmptyStateView(onCreateTap: { showingCreateSheet = true })
                } else {
                    ScrollView {
                        LazyVStack(spacing: 24) {
                            QuickActionsBar(
                                showingStatistics: $showingStatistics,
                                showingCalendar: $showingCalendar,
                                showingMemories: $showingMemories,
                                hasMemories: hasMemoriesToday
                            )

                            if !unlockedCapsules.isEmpty {
                                CapsuleSection(
                                    title: "Ready to Open!",
                                    icon: "sparkles",
                                    capsules: unlockedCapsules,
                                    onTap: { selectedCapsule = $0 },
                                    onDelete: deleteCapsule
                                )
                            }

                            if !lockedCapsules.isEmpty {
                                CapsuleSection(
                                    title: "Waiting",
                                    icon: "hourglass",
                                    capsules: lockedCapsules,
                                    onTap: { selectedCapsule = $0 },
                                    onDelete: deleteCapsule
                                )
                            }

                            if !openedCapsules.isEmpty {
                                CapsuleSection(
                                    title: "Opened",
                                    icon: "envelope.open",
                                    capsules: openedCapsules,
                                    onTap: { selectedCapsule = $0 },
                                    onDelete: deleteCapsule
                                )
                            }
                        }
                        .padding()
                    }
                    .searchable(text: $searchText, prompt: "Search capsules")
                }
            }
            .navigationTitle("Time Capsules")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Toggle(isOn: $showSecretCapsules) {
                            Label("Show Secret", systemImage: "eye.slash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .symbolRenderingMode(.hierarchical)
                    }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingCreateSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.hierarchical)
                    }
                }
            }
            .sheet(isPresented: $showingCreateSheet) {
                CreateCapsuleView()
            }
            .sheet(item: $selectedCapsule) { capsule in
                CapsuleDetailView(capsule: capsule)
            }
            .sheet(isPresented: $showingStatistics) {
                StatisticsView()
            }
            .sheet(isPresented: $showingCalendar) {
                CalendarView()
            }
            .sheet(isPresented: $showingMemories) {
                MemoriesView()
            }
        }
    }

    private func deleteCapsule(_ capsule: TimeCapsule) {
        NotificationManager.shared.cancelNotification(for: capsule)
        modelContext.delete(capsule)
    }
}

struct QuickActionsBar: View {
    @Binding var showingStatistics: Bool
    @Binding var showingCalendar: Bool
    @Binding var showingMemories: Bool
    let hasMemories: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                QuickActionButton(
                    title: "Statistics",
                    icon: "chart.bar.fill",
                    color: .blue
                ) {
                    showingStatistics = true
                }

                QuickActionButton(
                    title: "Calendar",
                    icon: "calendar",
                    color: .orange
                ) {
                    showingCalendar = true
                }

                QuickActionButton(
                    title: "Memories",
                    icon: "memories",
                    color: .purple,
                    badge: hasMemories
                ) {
                    showingMemories = true
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    var badge: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.body)
                        .foregroundStyle(color)

                    if badge {
                        Circle()
                            .fill(.red)
                            .frame(width: 8, height: 8)
                            .offset(x: 2, y: -2)
                    }
                }

                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(color.opacity(0.1))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct CapsuleSection: View {
    let title: String
    let icon: String
    let capsules: [TimeCapsule]
    let onTap: (TimeCapsule) -> Void
    let onDelete: (TimeCapsule) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.secondary)

            ForEach(capsules, id: \.id) { capsule in
                CapsuleCardView(capsule: capsule)
                    .onTapGesture {
                        onTap(capsule)
                    }
                    .contextMenu {
                        if capsule.isUnlocked && !capsule.isOpened {
                            Button {
                                onTap(capsule)
                            } label: {
                                Label("Open", systemImage: "envelope.open")
                            }
                        }

                        Button(role: .destructive) {
                            onDelete(capsule)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [TimeCapsule.self, UserSettings.self], inMemory: true)
}
