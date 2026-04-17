//
//  ContentView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//

import SwiftUI

// Root navigation container. Hosts the four primary screens of the app as
// tabs: Home (task list), Add (create/edit), Calendar (month grid), and
// Settings. A single TaskViewModel instance is shared across every tab so
// that edits made on one screen are reflected immediately on the others.
struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    // Long-lived view model bound to the shared Core Data view context.
    // Using @StateObject ensures exactly one instance survives across
    // tab changes and re-renders.
    @StateObject private var taskVM: TaskViewModel

    init() {
        // The Core Data context is available via @Environment, but @StateObject
        // must be initialised in init(), so we grab it directly from the
        // shared PersistenceController here. The same context is used in
        // both places, so the view model stays in sync.
        _taskVM = StateObject(wrappedValue: TaskViewModel(context: PersistenceController.shared.container.viewContext))
    }

    var body: some View {
        TabView {
            HomeView(viewModel: taskVM)
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }

            AddTaskView(viewModel: taskVM)
                .tabItem {
                    Image(systemName: "plus.circle")
                    Text("Add")
                }

            CalendarTabView(viewModel: taskVM)
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Calendar")
                }

            SettingsView(viewModel: taskVM)
                .tabItem {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
        }
        .accentColor(.blue)
    }
}
