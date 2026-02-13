import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimeCapsule.unlockDate) private var capsules: [TimeCapsule]
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate = Date()
    @State private var selectedCapsule: TimeCapsule?

    private var capsulesForSelectedDate: [TimeCapsule] {
        capsules.filter { capsule in
            Calendar.current.isDate(capsule.unlockDate, inSameDayAs: selectedDate)
        }
    }

    private var datesWithCapsules: Set<Date> {
        Set(capsules.map { capsule in
            Calendar.current.startOfDay(for: capsule.unlockDate)
        })
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DatePicker(
                    "Select Date",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding()

                Divider()

                if capsulesForSelectedDate.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 50))
                            .foregroundStyle(.secondary)

                        Text("No capsules on this date")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(capsulesForSelectedDate, id: \.id) { capsule in
                                CalendarCapsuleRow(capsule: capsule)
                                    .onTapGesture {
                                        selectedCapsule = capsule
                                    }
                            }
                        }
                        .padding()
                    }
                }

                if !upcomingCapsules.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Upcoming")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(upcomingCapsules.prefix(5), id: \.id) { capsule in
                                    UpcomingCapsuleCard(capsule: capsule)
                                        .onTapGesture {
                                            selectedDate = capsule.unlockDate
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    .background(Color(.systemGray6))
                }
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button(action: { selectedDate = Date() }) {
                        Text("Today")
                    }
                }
            }
            .sheet(item: $selectedCapsule) { capsule in
                CapsuleDetailView(capsule: capsule)
            }
        }
    }

    private var upcomingCapsules: [TimeCapsule] {
        capsules.filter { !$0.isUnlocked }.sorted { $0.unlockDate < $1.unlockDate }
    }
}

struct CalendarCapsuleRow: View {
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
                    .font(.title2)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(capsule.title)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    if capsule.isOpened {
                        Label("Opened", systemImage: "envelope.open.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else if capsule.isUnlocked {
                        Label("Ready", systemImage: "sparkles")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    } else {
                        Label(capsule.timeRemaining, systemImage: "lock.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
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

struct UpcomingCapsuleCard: View {
    let capsule: TimeCapsule

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(capsule.mood.emoji)
                    .font(.title2)
                Spacer()
                Text(capsule.unlockDate.formatted(.dateTime.month(.abbreviated).day()))
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }

            Text(capsule.title)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(2)

            Text(capsule.timeRemaining)
                .font(.caption)
                .foregroundStyle(capsule.coverColor.gradientColors.first ?? .purple)
        }
        .padding()
        .frame(width: 160)
        .background(
            LinearGradient(
                colors: [capsule.coverColor.gradientColors.first?.opacity(0.2) ?? .clear, .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(capsule.coverColor.gradientColors.first?.opacity(0.3) ?? .clear, lineWidth: 1)
        )
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: TimeCapsule.self, inMemory: true)
}
