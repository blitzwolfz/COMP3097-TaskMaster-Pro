import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var taskVM: TaskViewModel

    init() {
        // Temporary context; will be replaced via environment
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
