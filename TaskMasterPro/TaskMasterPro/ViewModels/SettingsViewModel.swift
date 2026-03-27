import Foundation
import SwiftUI

class SettingsViewModel: ObservableObject {
    @AppStorage("darkMode") var darkMode: Bool = false
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("defaultPriority") var defaultPriority: String = "Medium"

    let priorityOptions = ["Low", "Medium", "High"]

    func exportCSV(tasks: [TaskEntity]) -> String {
        var csv = "Title,Description,Category,Due Date,Priority,Status,Type\n"
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        for task in tasks {
            let title = (task.title ?? "").replacingOccurrences(of: ",", with: ";")
            let desc = (task.taskDescription ?? "").replacingOccurrences(of: ",", with: ";")
            let cat = task.category ?? ""
            let due = task.dueDate != nil ? formatter.string(from: task.dueDate!) : ""
            let priority = task.priority ?? ""
            let status = task.status ?? ""
            let type = task.taskType ?? ""
            csv += "\(title),\(desc),\(cat),\(due),\(priority),\(status),\(type)\n"
        }
        return csv
    }
}
