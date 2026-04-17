//
//  TaskDetailView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Full-screen detail view for a single task. Shows all metadata, any
//  subtasks (for Checklist-type tasks), and action buttons to mark
//  complete, edit, or delete the task.
//

import SwiftUI

struct TaskDetailView: View {
    let task: TaskEntity
    @ObservedObject var viewModel: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirm = false
    @State private var showEditSheet = false

    var sortedSubtasks: [SubtaskEntity] {
        guard let subs = task.subtasks as? Set<SubtaskEntity> else { return [] }
        return subs.sorted { $0.sortOrder < $1.sortOrder }
    }

    var priorityColor: Color {
        switch task.priority {
        case "High": return .red
        case "Medium": return .orange
        case "Low": return .green
        default: return .gray
        }
    }

    var dueDateFormatted: String {
        guard let date = task.dueDate else { return "Not set" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy, h:mm a"
        return formatter.string(from: date)
    }

    var creationDateFormatted: String {
        guard let date = task.creationDate else { return "Unknown" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Title and status
                    VStack(alignment: .leading, spacing: 8) {
                        Text(task.title ?? "Untitled")
                            .font(.system(size: 24, weight: .bold))

                        StatusBadgeView(status: task.status ?? "Pending")
                    }

                    // Details card
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(label: "Category", value: "\(task.category ?? "") · COMP3097")
                        DetailRow(label: "Type", value: task.taskType ?? "Standard")
                        HStack {
                            Text("Priority")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                            Spacer()
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(priorityColor)
                                    .frame(width: 8, height: 8)
                                Text(task.priority ?? "Medium")
                                    .font(.system(size: 15))
                                    .foregroundColor(priorityColor)
                            }
                        }
                        DetailRow(label: "Due Date", value: dueDateFormatted)
                        DetailRow(label: "Created", value: creationDateFormatted)
                        DetailRow(label: "Reminder", value: task.reminderTime ?? "None")

                        if task.taskType == "Timed" && task.timedDuration > 0 {
                            DetailRow(label: "Duration", value: "\(task.timedDuration) minutes")
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(12)

                    // Subtasks (for checklist type)
                    if task.taskType == "Checklist" && !sortedSubtasks.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Subtasks")
                                .font(.system(size: 17, weight: .bold))

                            ForEach(sortedSubtasks, id: \.id) { subtask in
                                HStack(spacing: 12) {
                                    Button(action: {
                                        viewModel.toggleSubtask(subtask)
                                    }) {
                                        Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 22))
                                            .foregroundColor(subtask.isCompleted ? .green : Color(.systemGray3))
                                    }

                                    Text(subtask.title ?? "")
                                        .font(.system(size: 15))
                                        .strikethrough(subtask.isCompleted)
                                        .foregroundColor(subtask.isCompleted ? .gray : .primary)

                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    // Description
                    if let desc = task.taskDescription, !desc.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.system(size: 17, weight: .bold))
                            Text(desc)
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                        }
                    }

                    // Action Buttons
                    HStack(spacing: 12) {
                        Button(action: {
                            viewModel.markComplete(task)
                            dismiss()
                        }) {
                            Text("Mark Complete")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.green)
                                .cornerRadius(10)
                        }
                        .disabled(task.status == "Done")

                        Button(action: { showEditSheet = true }) {
                            Text("Edit Task")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.blue)
                                .cornerRadius(10)
                        }

                        Button(action: { showDeleteConfirm = true }) {
                            Text("Delete")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.blue)
                    }
                }
            }
            .alert("Delete Task?", isPresented: $showDeleteConfirm) {
                Button("Delete", role: .destructive) {
                    viewModel.deleteTask(task)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to delete this task? This action cannot be undone.")
            }
            .sheet(isPresented: $showEditSheet) {
                AddTaskView(
                    viewModel: viewModel,
                    editingTask: task,
                    onDismiss: { showEditSheet = false }
                )
            }
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 15))
        }
    }
}
