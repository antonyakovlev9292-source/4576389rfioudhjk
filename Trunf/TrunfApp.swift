import SwiftUI
import SwiftData

@main
struct TrunfApp: App {
    
    
    @State private var targetUrlString: String?
    @State private var configState: ConfigRetrievalState = .pending
    @State private var currentViewState: ApplicationViewState = .initialScreen
    
    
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
            
            ZStack {
                switch currentViewState {
                case .initialScreen:
                    SplashScreenView()
                       
                    
                case .primaryInterface:
                    RootView()
                        .task {
                            _ = await NotificationManager.shared.requestAuthorization()
                            NotificationManager.shared.clearBadge()
                        }
                        
                    
                case .browserContent(let urlString):
                    if let validUrl = URL(string: urlString) {
                        BrowserContentView(targetUrl: validUrl.absoluteString)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color.black)
                            .ignoresSafeArea(.all, edges: .bottom)
                    } else {
                        Text("Invalid URL")
                    }
                    
                case .failureMessage(let errorMessage):
                    VStack(spacing: 20) {
                        Text("Error")
                            .font(.title)
                            .foregroundColor(.red)
                        Text(errorMessage)
                        Button("Retry") {
                            Task { await fetchConfigurationAndNavigate() }
                        }
                    }
                    .padding()
                }
            }
            .task {
                await fetchConfigurationAndNavigate()
            }
            .onChange(of: configState, initial: true) { oldValue, newValue in
                if case .completed = newValue, let url = targetUrlString, !url.isEmpty {
                    Task {
                        await verifyUrlAndNavigate(targetUrl: url)
                    }
                }
            }
            
        }
        .modelContainer(sharedModelContainer)
    }
    
    
    private func fetchConfigurationAndNavigate() async {
        await MainActor.run { currentViewState = .initialScreen }
        
        let (url, state) = await DynamicConfigService.instance.retrieveTargetUrl()
        print("URL: \(url)")
        print("State: \(state)")
        
        await MainActor.run {
            self.targetUrlString = url
            self.configState = state
        }
        
        if url == nil || url?.isEmpty == true {
            navigateToPrimaryInterface()
        }
    }
    
    private func navigateToPrimaryInterface() {
        withAnimation {
            currentViewState = .primaryInterface
        }
    }
    
    private func verifyUrlAndNavigate(targetUrl: String) async {
        guard let url = URL(string: targetUrl) else {
            navigateToPrimaryInterface()
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "HEAD"
        urlRequest.timeoutInterval = 10
        
        do {
            let (_, httpResponse) = try await URLSession.shared.data(for: urlRequest)
            
            if let response = httpResponse as? HTTPURLResponse,
               (200...299).contains(response.statusCode) {
                await MainActor.run {
                    currentViewState = .browserContent(targetUrl)
                }
            } else {
                navigateToPrimaryInterface()
            }
        } catch {
            navigateToPrimaryInterface()
        }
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
