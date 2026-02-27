import SwiftUI
import SwiftData
import PhotosUI
import AVKit

struct CreateCapsuleView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var message = ""
    @State private var unlockDate = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var selectedMood: CapsuleMood = .happy
    @State private var selectedColor: CapsuleColor = .purple
    @State private var selectedTemplate: CapsuleTemplate = .none
    @State private var isSecret = false

    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var loadedImages: [Data] = []
    @State private var selectedVideos: [PhotosPickerItem] = []
    @State private var loadedVideos: [(data: Data, thumbnail: Data?, duration: TimeInterval)] = []

    @State private var currentStep = 0
    @State private var isLoading = false

    private let steps = ["Template", "Basics", "Mood", "Media", "Date", "Privacy"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                StepIndicator(steps: steps, currentStep: currentStep)
                    .padding()

                TabView(selection: $currentStep) {
                    TemplateStep(selectedTemplate: $selectedTemplate, title: $title, message: $message, unlockDate: $unlockDate)
                        .tag(0)

                    BasicInfoStep(title: $title, message: $message)
                        .tag(1)

                    MoodColorStep(selectedMood: $selectedMood, selectedColor: $selectedColor)
                        .tag(2)

                    MediaStep(
                        selectedPhotos: $selectedPhotos,
                        loadedImages: $loadedImages,
                        selectedVideos: $selectedVideos,
                        loadedVideos: $loadedVideos
                    )
                    .tag(3)

                    DateStep(unlockDate: $unlockDate)
                        .tag(4)

                    PrivacyStep(isSecret: $isSecret)
                        .tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)

                HStack(spacing: 16) {
                    if currentStep > 0 {
                        Button(action: { currentStep -= 1 }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray5))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    Button(action: {
                        if currentStep < steps.count - 1 {
                            currentStep += 1
                        } else {
                            saveCapsule()
                        }
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(currentStep == steps.count - 1 ? "Create Capsule" : "Next")
                                if currentStep < steps.count - 1 {
                                    Image(systemName: "chevron.right")
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: selectedColor.gradientColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(isLoading || (currentStep == 1 && title.isEmpty))
                }
                .padding()
            }
            .navigationTitle("New Capsule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveCapsule() {
        isLoading = true

        let capsule = TimeCapsule(
            title: title,
            message: message,
            unlockDate: unlockDate,
            mood: selectedMood,
            coverColor: selectedColor,
            isSecret: isSecret,
            template: selectedTemplate
        )

        for imageData in loadedImages {
            let photo = CapsulePhoto(imageData: imageData)
            capsule.photos.append(photo)
        }

        for video in loadedVideos {
            let videoModel = CapsuleVideo(
                videoData: video.data,
                thumbnailData: video.thumbnail,
                duration: video.duration
            )
            capsule.videos.append(videoModel)
        }

        modelContext.insert(capsule)

        NotificationManager.shared.scheduleNotification(for: capsule)

        isLoading = false
        dismiss()
    }
}

struct TemplateStep: View {
    @Binding var selectedTemplate: CapsuleTemplate
    @Binding var title: String
    @Binding var message: String
    @Binding var unlockDate: Date

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Choose a Template")
                        .font(.headline)

                    Text("Start with a template or create from scratch")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(CapsuleTemplate.allCases, id: \.self) { template in
                        TemplateCard(
                            template: template,
                            isSelected: selectedTemplate == template
                        ) {
                            selectedTemplate = template
                            if template != .none {
                                title = template.suggestedTitle
                                message = template.suggestedMessage
                                unlockDate = Calendar.current.date(byAdding: template.suggestedDuration, to: Date()) ?? Date()
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding()
        }
    }
}

struct TemplateCard: View {
    let template: CapsuleTemplate
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.accentColor.opacity(0.2) : Color(.systemGray5))
                        .frame(width: 50, height: 50)

                    Image(systemName: template.icon)
                        .font(.title2)
                        .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                }

                Text(template.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct BasicInfoStep: View {
    @Binding var title: String
    @Binding var message: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Capsule Title")
                        .font(.headline)

                    TextField("My message to the future...", text: $title)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Message")
                        .font(.headline)

                    TextEditor(text: $message)
                        .frame(minHeight: 200)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(alignment: .topLeading) {
                            if message.isEmpty {
                                Text("Write something meaningful for your future self...")
                                    .foregroundStyle(.tertiary)
                                    .padding(16)
                                    .allowsHitTesting(false)
                            }
                        }
                }

                Spacer()
            }
            .padding()
        }
    }
}

struct MoodColorStep: View {
    @Binding var selectedMood: CapsuleMood
    @Binding var selectedColor: CapsuleColor

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("How are you feeling?")
                        .font(.headline)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                        ForEach(CapsuleMood.allCases, id: \.self) { mood in
                            MoodButton(mood: mood, isSelected: selectedMood == mood) {
                                selectedMood = mood
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text("Capsule Color")
                        .font(.headline)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 12) {
                        ForEach(CapsuleColor.allCases, id: \.self) { color in
                            ColorButton(color: color, isSelected: selectedColor == color) {
                                selectedColor = color
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Preview")
                        .font(.headline)

                    CapsuleCardView(capsule: TimeCapsule(
                        title: "Your Capsule",
                        message: "",
                        unlockDate: Date().addingTimeInterval(86400),
                        mood: selectedMood,
                        coverColor: selectedColor
                    ))
                }

                Spacer()
            }
            .padding()
        }
    }
}

struct MoodButton: View {
    let mood: CapsuleMood
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.largeTitle)
                Text(mood.name)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ColorButton: View {
    let color: CapsuleColor
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: color.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                )
                .shadow(color: color.gradientColors.first?.opacity(0.5) ?? .clear, radius: isSelected ? 8 : 0)
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

struct MediaStep: View {
    @Binding var selectedPhotos: [PhotosPickerItem]
    @Binding var loadedImages: [Data]
    @Binding var selectedVideos: [PhotosPickerItem]
    @Binding var loadedVideos: [(data: Data, thumbnail: Data?, duration: TimeInterval)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Photos")
                        .font(.headline)

                    Text("Add photos to your time capsule")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    PhotosPicker(selection: $selectedPhotos, maxSelectionCount: 10, matching: .images) {
                        HStack {
                            Image(systemName: "photo.on.rectangle.angled")
                            Text("Select Photos (\(loadedImages.count)/10)")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .onChange(of: selectedPhotos) { _, newValue in
                        Task {
                            loadedImages = []
                            for item in newValue {
                                if let data = try? await item.loadTransferable(type: Data.self) {
                                    loadedImages.append(data)
                                }
                            }
                        }
                    }

                    if !loadedImages.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(loadedImages.indices, id: \.self) { index in
                                    if let uiImage = UIImage(data: loadedImages[index]) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                }
                            }
                        }
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Videos")
                        .font(.headline)

                    Text("Add short videos (max 30 seconds each)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    PhotosPicker(selection: $selectedVideos, maxSelectionCount: 3, matching: .videos) {
                        HStack {
                            Image(systemName: "video.fill")
                            Text("Select Videos (\(loadedVideos.count)/3)")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .onChange(of: selectedVideos) { _, newValue in
                        Task {
                            loadedVideos = []
                            for item in newValue {
                                if let movie = try? await item.loadTransferable(type: Data.self) {
                                    loadedVideos.append((data: movie, thumbnail: nil, duration: 0))
                                }
                            }
                        }
                    }

                    if !loadedVideos.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(loadedVideos.indices, id: \.self) { index in
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(.systemGray5))
                                            .frame(width: 80, height: 80)

                                        Image(systemName: "play.circle.fill")
                                            .font(.title)
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding()
        }
    }
}

struct DateStep: View {
    @Binding var unlockDate: Date

    let presetDates: [(String, DateComponents)] = [
        ("1 week", DateComponents(weekOfYear: 1)),
        ("1 month", DateComponents(month: 1)),
        ("6 months", DateComponents(month: 6)),
        ("1 year", DateComponents(year: 1)),
        ("5 years", DateComponents(year: 5)),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("When to open the capsule?")
                        .font(.headline)

                    Text("Choose when the capsule will become available")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Select")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    FlowLayout(spacing: 8) {
                        ForEach(presetDates, id: \.0) { preset in
                            Button(action: {
                                unlockDate = Calendar.current.date(byAdding: preset.1, to: Date()) ?? Date()
                            }) {
                                Text(preset.0)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color(.systemGray6))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Or select an exact date")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    DatePicker(
                        "Unlock Date",
                        selection: $unlockDate,
                        in: Date()...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.graphical)
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                HStack {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(.secondary)

                    Text("Capsule will unlock on \(unlockDate.formatted(date: .long, time: .shortened))")
                        .font(.subheadline)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()
            }
            .padding()
        }
    }
}

struct PrivacyStep: View {
    @Binding var isSecret: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Privacy Settings")
                        .font(.headline)

                    Text("Control the visibility of your capsule")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Toggle(isOn: $isSecret) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.purple.opacity(0.15))
                                .frame(width: 44, height: 44)

                            Image(systemName: "eye.slash.fill")
                                .foregroundStyle(.purple)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Secret Capsule")
                                .font(.headline)

                            Text("Hide from main list")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(.blue)

                    Text("Secret capsules won't appear in your main list unless you enable \"Show Secret\" in the menu.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()
            }
            .padding()
        }
    }
}

struct StepIndicator: View {
    let steps: [String]
    let currentStep: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<steps.count, id: \.self) { index in
                VStack(spacing: 4) {
                    Circle()
                        .fill(index <= currentStep ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 8, height: 8)

                    Text(steps[index])
                        .font(.caption2)
                        .foregroundStyle(index == currentStep ? .primary : .secondary)
                }

                if index < steps.count - 1 {
                    Rectangle()
                        .fill(index < currentStep ? Color.accentColor : Color(.systemGray4))
                        .frame(height: 2)
                }
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
                self.size.width = max(self.size.width, x)
            }
            self.size.height = y + rowHeight
        }
    }
}

#Preview {
    CreateCapsuleView()
        .modelContainer(for: TimeCapsule.self, inMemory: true)
}
