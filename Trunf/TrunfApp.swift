import SwiftUI
import SwiftData

@main
struct TrunfApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TimeCapsule.self,
            CapsulePhoto.self,
            CapsuleVideo.self,
            AppStatistics.self,
            UserSettings.self,
        ])

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            print("Failed to create ModelContainer: \(error)")
            print("Attempting to delete old store and create fresh one...")

            let url = URL.applicationSupportDirectory.appending(path: "default.store")

            if FileManager.default.fileExists(atPath: url.path()) {
                do {
                    try FileManager.default.removeItem(at: url)
                    print("Deleted old store successfully")
                } catch {
                    print("Failed to delete old store: \(error)")
                }
            }

            let storeURL = URL.applicationSupportDirectory
            if let files = try? FileManager.default.contentsOfDirectory(at: storeURL, includingPropertiesForKeys: nil) {
                for file in files where file.lastPathComponent.contains("default") {
                    try? FileManager.default.removeItem(at: file)
                }
            }

            do {
                return try ModelContainer(for: schema, configurations: [modelConfiguration])
            } catch {
                fatalError("Could not create ModelContainer after cleanup: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .task {
                    _ = await NotificationManager.shared.requestAuthorization()
                    NotificationManager.shared.clearBadge()
                }
        }
        .modelContainer(sharedModelContainer)
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var userSettings: [UserSettings]

    @State private var isUnlocked = false
    @State private var isInitialized = false

    private var settings: UserSettings? {
        userSettings.first
    }

    private var hasCompletedOnboarding: Bool {
        settings?.hasCompletedOnboarding ?? false
    }

    private var needsLock: Bool {
        settings?.appLockEnabled == true && settings?.useBiometricAuth == true
    }

    var body: some View {
        Group {
            if !isInitialized {
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: "#667eea"), Color(hex: "#764ba2")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()

                    VStack(spacing: 20) {
                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.white)

                        ProgressView()
                            .tint(.white)
                    }
                }
            } else if !hasCompletedOnboarding {
                OnboardingView(hasCompletedOnboarding: Binding(
                    get: { hasCompletedOnboarding },
                    set: { newValue in
                        if newValue {
                            saveOnboardingCompleted()
                        }
                    }
                ))
            } else if needsLock && !isUnlocked {
                LockScreenView(isUnlocked: $isUnlocked)
            } else {
                HomeView()
            }
        }
        .onAppear {
            initializeSettings()
        }
    }

    private func initializeSettings() {
        if settings == nil {
            let newSettings = UserSettings()
            modelContext.insert(newSettings)
        }

        if let existingSettings = settings {
            if !existingSettings.appLockEnabled || !existingSettings.useBiometricAuth {
                isUnlocked = true
            }
        }

        isInitialized = true
    }

    private func saveOnboardingCompleted() {
        if let existingSettings = settings {
            existingSettings.hasCompletedOnboarding = true
            try? modelContext.save()
        }
    }
}
