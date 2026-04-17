//
//  AddTaskView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Form used both as the "Add" tab (create mode) and as an edit sheet from
//  TaskDetailView. Collects every field supported by TaskEntity and
//  adaptively reveals subtask rows or a duration stepper based on the
//  selected task type.
//

import SwiftUI

struct AddTaskView: View {
    @ObservedObject var viewModel: TaskViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel

    @State private var title = ""
    @State private var description = ""
    @State private var selectedCategory = "Personal"
    @State private var dueDate = Date()
    @State private var priority = "Medium"
    @State private var taskType = "Standard"
    @State private var reminderTime = "30 min before"
    @State private var subtaskTitles: [String] = [""]
    @State private var timedDuration: Int = 30
    @State private var showingSaved = false

    // For editing
    var editingTask: TaskEntity?
    var onDismiss: (() -> Void)?

    let priorities = ["Low", "Medium", "High"]
    let taskTypes = ["Standard", "Checklist", "Timed"]
    let reminders = ["15 min before", "30 min before", "1 hour before", "1 day before"]

    var isEditing: Bool { editingTask != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Task Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Task Title")
                            .font(.system(size: 15, weight: .semibold))
                        TextField("Enter task name...", text: $title)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(10)
                    }

                    // Description
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Description")
                            .font(.system(size: 15, weight: .semibold))
                        TextField("Add details...", text: $description, axis: .vertical)
                            .lineLimit(3...6)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(10)
                    }

                    // Category
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Category")
                            .font(.system(size: 15, weight: .semibold))
                        Menu {
                            ForEach(viewModel.categoryNames, id: \.self) { cat in
                                Button(cat) { selectedCategory = cat }
                            }
                        } label: {
                            HStack {
                                Text(selectedCategory)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                                    .font(.system(size: 14))
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(10)
                        }
                    }

                    // Due Date
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Due Date")
                            .font(.system(size: 15, weight: .semibold))
                        DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                            .labelsHidden()
                            .padding(8)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(10)
                    }

                    // Priority
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Priority")
                            .font(.system(size: 15, weight: .semibold))
                        HStack(spacing: 12) {
                            ForEach(priorities, id: \.self) { p in
                                Button(action: { priority = p }) {
                                    Text(p)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(priority == p ? .white : priorityColor(p))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(priority == p ? priorityColor(p) : Color.clear)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(priorityColor(p), lineWidth: 1.5)
                                        )
                                }
                            }
                        }
                    }

                    // Task Type
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Task Type")
                            .font(.system(size: 15, weight: .semibold))
                        HStack(spacing: 12) {
                            ForEach(taskTypes, id: \.self) { type in
                                Button(action: { taskType = type }) {
                                    Text(type)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(taskType == type ? .white : .blue)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(taskType == type ? Color.blue : Color.clear)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color.blue, lineWidth: 1.5)
                                        )
                                }
                            }
                        }
                    }

                    // Subtasks (for Checklist type)
                    if taskType == "Checklist" {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Subtasks")
                                .font(.system(size: 15, weight: .semibold))
                            ForEach(subtaskTitles.indices, id: \.self) { index in
                                HStack {
                                    TextField("Subtask \(index + 1)", text: $subtaskTitles[index])
                                        .textFieldStyle(.plain)
                                        .padding(10)
                                        .background(Color(.secondarySystemGroupedBackground))
                                        .cornerRadius(8)

                                    if subtaskTitles.count > 1 {
                                        Button(action: { subtaskTitles.remove(at: index) }) {
                                            Image(systemName: "minus.circle.fill")
                                                .foregroundColor(.red)
                                        }
                                    }
                                }
                            }
                            Button(action: { subtaskTitles.append("") }) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("Add Subtask")
                                }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.blue)
                            }
                        }
                    }

                    // Timed duration
                    if taskType == "Timed" {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Estimated Duration (minutes)")
                                .font(.system(size: 15, weight: .semibold))
                            Stepper("\(timedDuration) min", value: $timedDuration, in: 5...480, step: 5)
                                .padding(12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(10)
                        }
                    }

                    // Reminder
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Reminder")
                            .font(.system(size: 15, weight: .semibold))
                        Menu {
                            ForEach(reminders, id: \.self) { r in
                                Button(r) { reminderTime = r }
                            }
                        } label: {
                            HStack {
                                Text(reminderTime)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.gray)
                                    .font(.system(size: 14))
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(10)
                        }
                    }

                    // Save Button
                    Button(action: saveTask) {
                        Text(isEditing ? "Update Task" : "Save Task")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(canSave ? Color.blue : Color.gray)
                            .cornerRadius(14)
                    }
                    .disabled(!canSave)
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(isEditing ? "Edit Task" : "Add New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isEditing {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { onDismiss?() }
                    }
                }
            }
            .alert("Task Saved!", isPresented: $showingSaved) {
                Button("OK") { resetForm() }
            }
            .onAppear {
                if let task = editingTask {
                    loadTask(task)
                } else {
                    priority = settingsVM.defaultPriority
                }
            }
        }
    }

    // True only when all required fields are populated. Currently the
    // title is the only mandatory field, but centralising the check here
    // makes it easy to add more later without touching the button site.
    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func saveTask() {
        if let task = editingTask {
            viewModel.updateTask(
                task,
                title: title,
                description: description,
                category: selectedCategory,
                dueDate: dueDate,
                priority: priority,
                taskType: taskType,
                reminderTime: reminderTime,
                subtaskTitles: subtaskTitles,
                timedDuration: timedDuration
            )
            onDismiss?()
        } else {
            viewModel.createTask(
                title: title,
                description: description,
                category: selectedCategory,
                dueDate: dueDate,
                priority: priority,
                taskType: taskType,
                reminderTime: reminderTime,
                subtaskTitles: subtaskTitles,
                timedDuration: timedDuration
            )
            showingSaved = true
        }
    }

    private func loadTask(_ task: TaskEntity) {
        title = task.title ?? ""
        description = task.taskDescription ?? ""
        selectedCategory = task.category ?? "Personal"
        dueDate = task.dueDate ?? Date()
        priority = task.priority ?? "Medium"
        taskType = task.taskType ?? "Standard"
        reminderTime = task.reminderTime ?? "30 min before"
        timedDuration = Int(task.timedDuration)

        if let subs = task.subtasks as? Set<SubtaskEntity> {
            let sorted = subs.sorted { $0.sortOrder < $1.sortOrder }
            subtaskTitles = sorted.map { $0.title ?? "" }
        }
        if subtaskTitles.isEmpty { subtaskTitles = [""] }
    }

    private func resetForm() {
        title = ""
        description = ""
        selectedCategory = "Personal"
        dueDate = Date()
        priority = settingsVM.defaultPriority
        taskType = "Standard"
        reminderTime = "30 min before"
        subtaskTitles = [""]
        timedDuration = 30
    }

    private func priorityColor(_ p: String) -> Color {
        switch p {
        case "High": return .red
        case "Medium": return .orange
        case "Low": return .green
        default: return .gray
        }
    }
}
