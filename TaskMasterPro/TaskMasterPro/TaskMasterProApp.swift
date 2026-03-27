import SwiftUI

@main
struct TaskMasterProApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var settingsVM = SettingsViewModel()
    @State private var showLaunch = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showLaunch {
                    LaunchScreenView()
                        .transition(.opacity)
                } else {
                    ContentView()
                        .environment(\.managedObjectContext, persistenceController.container.viewContext)
                        .environmentObject(settingsVM)
                        .preferredColorScheme(settingsVM.darkMode ? .dark : .light)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: showLaunch)
            .onAppear {
                PersistenceController.seedDummyTasks(context: persistenceController.container.viewContext)
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    showLaunch = false
                }
            }
        }
    }
}
