//
//  TaskMasterProApp.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//

import SwiftUI

// Application entry point. Owns the Core Data stack and shared settings,
// then briefly shows a branded launch screen before revealing the tabbed UI.
@main
struct TaskMasterProApp: App {
    // Shared Core Data persistence controller (singleton). Holds the
    // NSPersistentContainer and its view context used throughout the app.
    let persistenceController = PersistenceController.shared

    // App-wide user preferences (dark mode, notifications, default priority).
    // Declared here so every tab can access the same settings object.
    @StateObject private var settingsVM = SettingsViewModel()

    // Controls whether the launch screen is currently visible.
    @State private var showLaunch = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showLaunch {
                    // Branded splash shown for ~2 seconds on cold start.
                    LaunchScreenView()
                        .transition(.opacity)
                } else {
                    // Main content tree. Core Data context and settings are
                    // injected into the environment so any descendant view
                    // can read them without prop-drilling.
                    ContentView()
                        .environment(\.managedObjectContext, persistenceController.container.viewContext)
                        .environmentObject(settingsVM)
                        .preferredColorScheme(settingsVM.darkMode ? .dark : .light)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: showLaunch)
            .onAppear {
                // Populate sample tasks on very first launch so the UI is not
                // empty during demos. No-op once the store contains data.
                PersistenceController.seedDummyTasks(context: persistenceController.container.viewContext)
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    showLaunch = false
                }
            }
        }
    }
}
