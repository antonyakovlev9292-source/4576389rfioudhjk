import Foundation
import SwiftData

@Model
final class TimeCapsule {
    var id: UUID
    var title: String
    var message: String
    var createdAt: Date
    var unlockDate: Date
    var isOpened: Bool
    var openedAt: Date?
    var mood: CapsuleMood
    var coverColor: CapsuleColor
    var isSecret: Bool
    var template: CapsuleTemplate?

    @Relationship(deleteRule: .cascade)
    var photos: [CapsulePhoto]

    @Relationship(deleteRule: .cascade)
    var videos: [CapsuleVideo]

    init(
        title: String,
        message: String,
        unlockDate: Date,
        mood: CapsuleMood = .happy,
        coverColor: CapsuleColor = .purple,
        isSecret: Bool = false,
        template: CapsuleTemplate? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.message = message
        self.createdAt = Date()
        self.unlockDate = unlockDate
        self.isOpened = false
        self.openedAt = nil
        self.mood = mood
        self.coverColor = coverColor
        self.isSecret = isSecret
        self.template = template
        self.photos = []
        self.videos = []
    }

    var isUnlocked: Bool {
        Date() >= unlockDate
    }

    var timeRemaining: String {
        guard !isUnlocked else { return "Ready to open!" }

        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: Date(), to: unlockDate)

        if let years = components.year, years > 0 {
            return "\(years) \(years == 1 ? "year" : "years")"
        } else if let months = components.month, months > 0 {
            return "\(months) \(months == 1 ? "month" : "months")"
        } else if let days = components.day, days > 0 {
            return "\(days) \(days == 1 ? "day" : "days")"
        } else if let hours = components.hour, hours > 0 {
            return "\(hours) \(hours == 1 ? "hour" : "hours")"
        } else if let minutes = components.minute, minutes > 0 {
            return "\(minutes) \(minutes == 1 ? "minute" : "minutes")"
        }

        return "Soon!"
    }

    var daysUntilUnlock: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: unlockDate)
        return max(0, components.day ?? 0)
    }

    var progressPercentage: Double {
        let totalDuration = unlockDate.timeIntervalSince(createdAt)
        let elapsed = Date().timeIntervalSince(createdAt)
        guard totalDuration > 0 else { return 1.0 }
        return min(1.0, max(0.0, elapsed / totalDuration))
    }
}

enum CapsuleMood: String, Codable, CaseIterable {
    case happy = "happy"
    case excited = "excited"
    case grateful = "grateful"
    case hopeful = "hopeful"
    case nostalgic = "nostalgic"
    case love = "love"

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .excited: return "🎉"
        case .grateful: return "🙏"
        case .hopeful: return "✨"
        case .nostalgic: return "🥹"
        case .love: return "❤️"
        }
    }

    var name: String {
        switch self {
        case .happy: return "Happy"
        case .excited: return "Excited"
        case .grateful: return "Grateful"
        case .hopeful: return "Hopeful"
        case .nostalgic: return "Nostalgic"
        case .love: return "Love"
        }
    }
}

enum CapsuleColor: String, Codable, CaseIterable {
    case purple = "purple"
    case blue = "blue"
    case green = "green"
    case orange = "orange"
    case pink = "pink"
    case teal = "teal"

    var gradient: [String] {
        switch self {
        case .purple: return ["#667eea", "#764ba2"]
        case .blue: return ["#4facfe", "#00f2fe"]
        case .green: return ["#43e97b", "#38f9d7"]
        case .orange: return ["#fa709a", "#fee140"]
        case .pink: return ["#f093fb", "#f5576c"]
        case .teal: return ["#4fd1c5", "#38b2ac"]
        }
    }
}

enum CapsuleTemplate: String, Codable, CaseIterable {
    case none = "none"
    case newYear = "new_year"
    case birthday = "birthday"
    case graduation = "graduation"
    case wedding = "wedding"
    case baby = "baby"
    case travel = "travel"
    case goals = "goals"

    var name: String {
        switch self {
        case .none: return "None"
        case .newYear: return "New Year"
        case .birthday: return "Birthday"
        case .graduation: return "Graduation"
        case .wedding: return "Wedding"
        case .baby: return "Baby"
        case .travel: return "Travel"
        case .goals: return "Goals"
        }
    }

    var icon: String {
        switch self {
        case .none: return "square.grid.2x2"
        case .newYear: return "sparkles"
        case .birthday: return "gift"
        case .graduation: return "graduationcap"
        case .wedding: return "heart.circle"
        case .baby: return "stroller"
        case .travel: return "airplane"
        case .goals: return "target"
        }
    }

    var suggestedTitle: String {
        switch self {
        case .none: return ""
        case .newYear: return "My New Year Resolutions"
        case .birthday: return "Birthday Wishes"
        case .graduation: return "My Graduation Memories"
        case .wedding: return "Our Wedding Day"
        case .baby: return "Welcome to the World"
        case .travel: return "Travel Memories"
        case .goals: return "My Goals for the Future"
        }
    }

    var suggestedMessage: String {
        switch self {
        case .none: return ""
        case .newYear: return "This year I want to achieve..."
        case .birthday: return "On this special day, I want to remember..."
        case .graduation: return "As I graduate, I feel..."
        case .wedding: return "On our wedding day, I promise..."
        case .baby: return "Dear little one, when you read this..."
        case .travel: return "The best part of this trip was..."
        case .goals: return "In the future, I see myself..."
        }
    }

    var suggestedDuration: DateComponents {
        switch self {
        case .none: return DateComponents(month: 1)
        case .newYear: return DateComponents(year: 1)
        case .birthday: return DateComponents(year: 1)
        case .graduation: return DateComponents(year: 5)
        case .wedding: return DateComponents(year: 10)
        case .baby: return DateComponents(year: 18)
        case .travel: return DateComponents(month: 6)
        case .goals: return DateComponents(year: 1)
        }
    }
}

@Model
final class CapsulePhoto {
    var id: UUID
    var imageData: Data
    var caption: String?
    var addedAt: Date

    @Relationship(inverse: \TimeCapsule.photos)
    var capsule: TimeCapsule?

    init(imageData: Data, caption: String? = nil) {
        self.id = UUID()
        self.imageData = imageData
        self.caption = caption
        self.addedAt = Date()
    }
}

@Model
final class CapsuleVideo {
    var id: UUID
    var videoData: Data
    var thumbnailData: Data?
    var duration: TimeInterval
    var caption: String?
    var addedAt: Date

    @Relationship(inverse: \TimeCapsule.videos)
    var capsule: TimeCapsule?

    init(videoData: Data, thumbnailData: Data? = nil, duration: TimeInterval, caption: String? = nil) {
        self.id = UUID()
        self.videoData = videoData
        self.thumbnailData = thumbnailData
        self.duration = duration
        self.caption = caption
        self.addedAt = Date()
    }
}

@Model
final class AppStatistics {
    var id: UUID
    var totalCapsulesCreated: Int
    var totalCapsulesOpened: Int
    var totalPhotosAdded: Int
    var totalVideosAdded: Int
    var longestWaitDays: Int
    var shortestWaitDays: Int
    var firstCapsuleDate: Date?
    var lastActivityDate: Date?

    init() {
        self.id = UUID()
        self.totalCapsulesCreated = 0
        self.totalCapsulesOpened = 0
        self.totalPhotosAdded = 0
        self.totalVideosAdded = 0
        self.longestWaitDays = 0
        self.shortestWaitDays = Int.max
        self.firstCapsuleDate = nil
        self.lastActivityDate = nil
    }

    func recordCapsuleCreated() {
        totalCapsulesCreated += 1
        lastActivityDate = Date()
        if firstCapsuleDate == nil {
            firstCapsuleDate = Date()
        }
    }

    func recordCapsuleOpened(waitDays: Int) {
        totalCapsulesOpened += 1
        lastActivityDate = Date()
        if waitDays > longestWaitDays {
            longestWaitDays = waitDays
        }
        if waitDays < shortestWaitDays {
            shortestWaitDays = waitDays
        }
    }

    var averageWaitDays: Int {
        guard totalCapsulesOpened > 0 else { return 0 }
        return (longestWaitDays + shortestWaitDays) / 2
    }
}

@Model
final class UserSettings {
    var id: UUID
    var hasCompletedOnboarding: Bool
    var useBiometricAuth: Bool
    var appLockEnabled: Bool

    init() {
        self.id = UUID()
        self.hasCompletedOnboarding = false
        self.useBiometricAuth = false
        self.appLockEnabled = false
    }
}
