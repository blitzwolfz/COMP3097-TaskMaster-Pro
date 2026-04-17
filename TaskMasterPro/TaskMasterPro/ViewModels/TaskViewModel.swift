//
//  TaskViewModel.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Central view model coordinating task data for every screen. Handles
//  Core Data reads/writes, filtering by category and keyword, calendar
//  look-ups, and automatic overdue detection.
//

import Foundation
import CoreData
import SwiftUI

class TaskViewModel: ObservableObject {
    private let viewContext: NSManagedObjectContext

    @Published var tasks: [TaskEntity] = []
    @Published var categories: [CategoryEntity] = []
    @Published var selectedCategory: String = "All"
    @Published var searchText: String = ""

    init(context: NSManagedObjectContext) {
        self.viewContext = context
        fetchTasks()
        fetchCategories()
    }

    // MARK: - Fetch

    func fetchTasks() {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        // Primary sort: earliest due date first. Tie-break on creationDate
        // so tasks added later appear below ones already on that day.
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \TaskEntity.dueDate, ascending: true),
            NSSortDescriptor(keyPath: \TaskEntity.creationDate, ascending: true)
        ]
        do {
            tasks = try viewContext.fetch(request)
            updateOverdueStatus()
        } catch {
            print("Failed to fetch tasks: \(error)")
        }
    }

    func fetchCategories() {
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CategoryEntity.name, ascending: true)]
        do {
            categories = try viewContext.fetch(request)
        } catch {
            print("Failed to fetch categories: \(error)")
        }
    }

    // MARK: - Filtered Tasks

    var filteredTasks: [TaskEntity] {
        var result = tasks

        if selectedCategory != "All" {
            result = result.filter { $0.category == selectedCategory }
        }

        if !searchText.isEmpty {
            result = result.filter {
                ($0.title ?? "").localizedCaseInsensitiveContains(searchText) ||
                ($0.taskDescription ?? "").localizedCaseInsensitiveContains(searchText)
            }
        }

        return result
    }

    var todayTaskCount: Int {
        tasks.filter { isToday($0.dueDate) }.count
    }

    var todayDoneCount: Int {
        tasks.filter { isToday($0.dueDate) && $0.status == "Done" }.count
    }

    var todayOverdueCount: Int {
        tasks.filter { isToday($0.dueDate) && $0.status == "Overdue" }.count
    }

    func tasksForDate(_ date: Date) -> [TaskEntity] {
        let calendar = Calendar.current
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return calendar.isDate(dueDate, inSameDayAs: date)
        }
    }

    // MARK: - CRUD

    func createTask(
        title: String,
        description: String,
        category: String,
        dueDate: Date,
        priority: String,
        taskType: String,
        reminderTime: String,
        subtaskTitles: [String],
        timedDuration: Int
    ) {
        let task = TaskEntity(context: viewContext)
        task.id = UUID()
        task.title = title
        task.taskDescription = description
        task.category = category
        task.dueDate = dueDate
        task.creationDate = Date()
        task.priority = priority
        task.status = "Pending"
        task.taskType = taskType
        task.reminderTime = reminderTime
        task.timedDuration = Int32(timedDuration)

        if taskType == "Checklist" {
            for (i, subtaskTitle) in subtaskTitles.enumerated() {
                guard !subtaskTitle.trimmingCharacters(in: .whitespaces).isEmpty else { continue }
                let sub = SubtaskEntity(context: viewContext)
                sub.id = UUID()
                sub.title = subtaskTitle
                sub.isCompleted = false
                sub.sortOrder = Int32(i)
                sub.task = task
            }
        }

        save()
        fetchTasks()
    }

    func updateTask(
        _ task: TaskEntity,
        title: String,
        description: String,
        category: String,
        dueDate: Date,
        priority: String,
        taskType: String,
        reminderTime: String,
        subtaskTitles: [String],
        timedDuration: Int
    ) {
        task.title = title
        task.taskDescription = description
        task.category = category
        task.dueDate = dueDate
        task.priority = priority
        task.taskType = taskType
        task.reminderTime = reminderTime
        task.timedDuration = Int32(timedDuration)

        // Update subtasks for checklist
        if taskType == "Checklist" {
            // Remove old subtasks
            if let existing = task.subtasks as? Set<SubtaskEntity> {
                for sub in existing {
                    viewContext.delete(sub)
                }
            }
            // Add new subtasks
            for (i, subtaskTitle) in subtaskTitles.enumerated() {
                guard !subtaskTitle.trimmingCharacters(in: .whitespaces).isEmpty else { continue }
                let sub = SubtaskEntity(context: viewContext)
                sub.id = UUID()
                sub.title = subtaskTitle
                sub.isCompleted = false
                sub.sortOrder = Int32(i)
                sub.task = task
            }
        }

        save()
        fetchTasks()
    }

    func deleteTask(_ task: TaskEntity) {
        viewContext.delete(task)
        save()
        fetchTasks()
    }

    func markComplete(_ task: TaskEntity) {
        task.status = "Done"
        // Mark all subtasks complete too
        if let subtasks = task.subtasks as? Set<SubtaskEntity> {
            for sub in subtasks {
                sub.isCompleted = true
            }
        }
        save()
        fetchTasks()
    }

    func toggleSubtask(_ subtask: SubtaskEntity) {
        subtask.isCompleted.toggle()
        save()
        fetchTasks()
    }

    func clearCompleted() {
        let completed = tasks.filter { $0.status == "Done" }
        for task in completed {
            viewContext.delete(task)
        }
        save()
        fetchTasks()
    }

    // MARK: - Helpers

    private func save() {
        do {
            try viewContext.save()
        } catch {
            print("Failed to save: \(error)")
        }
    }

    private func updateOverdueStatus() {
        let now = Date()
        var changed = false
        for task in tasks {
            if let dueDate = task.dueDate,
               dueDate < now,
               task.status != "Done" && task.status != "Overdue" {
                task.status = "Overdue"
                changed = true
            }
        }
        if changed { save() }
    }

    private func isToday(_ date: Date?) -> Bool {
        guard let date = date else { return false }
        return Calendar.current.isDateInToday(date)
    }

    // MARK: - Category Helpers

    var categoryNames: [String] {
        categories.compactMap { $0.name }
    }

    func colorForCategory(_ name: String) -> Color {
        guard let cat = categories.first(where: { $0.name == name }),
              let hex = cat.colorHex else {
            return .blue
        }
        return Color(hex: hex)
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 122, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
