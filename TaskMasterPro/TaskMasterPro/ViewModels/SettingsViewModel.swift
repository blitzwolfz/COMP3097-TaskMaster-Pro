//
//  SettingsViewModel.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Holds user preferences using @AppStorage (backed by UserDefaults) so
//  toggles survive app restarts, and exposes a helper that serialises the
//  current task list to CSV for the Settings "Export" action.
//

import Foundation
import SwiftUI

class SettingsViewModel: ObservableObject {
    @AppStorage("darkMode") var darkMode: Bool = false
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("defaultPriority") var defaultPriority: String = "Medium"

    let priorityOptions = ["Low", "Medium", "High"]

    // Produces a simple comma-separated export of every task. Commas inside
    // titles/descriptions are substituted with semicolons so they don't
    // break column alignment in spreadsheet apps.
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
