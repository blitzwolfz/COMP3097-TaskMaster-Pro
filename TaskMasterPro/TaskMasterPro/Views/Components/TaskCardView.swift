//
//  TaskCardView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Reusable card cell showing a single task in HomeView's list.
//

import SwiftUI

struct TaskCardView: View {
    let task: TaskEntity
    @ObservedObject var viewModel: TaskViewModel

    var priorityColor: Color {
        switch task.priority {
        case "High": return .red
        case "Medium": return .orange
        case "Low": return .green
        default: return .gray
        }
    }

    var dueDateText: String {
        guard let dueDate = task.dueDate else { return "" }
        let calendar = Calendar.current
        let formatter = DateFormatter()

        if calendar.isDateInToday(dueDate) {
            formatter.dateFormat = "'Today' h:mm a"
        } else if calendar.isDateInYesterday(dueDate) {
            return "Yesterday"
        } else if calendar.isDateInTomorrow(dueDate) {
            formatter.dateFormat = "'Tomorrow' h:mm a"
        } else {
            formatter.dateFormat = "MMM d, h:mm a"
        }
        return formatter.string(from: dueDate)
    }

    var categorySubtext: String {
        let cat = task.category ?? ""
        let type = task.taskType ?? ""
        if !type.isEmpty && type != "Standard" {
            return "\(cat) · \(type)"
        }
        return cat
    }

    var body: some View {
        HStack(spacing: 0) {
            // Priority color bar
            Rectangle()
                .fill(priorityColor)
                .frame(width: 4)
                .cornerRadius(2)

            HStack(spacing: 12) {
                // Checkbox
                Image(systemName: task.status == "Done" ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(task.status == "Done" ? .green : Color(.systemGray3))

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title ?? "Untitled")
                        .font(.system(size: 16, weight: .semibold))
                        .strikethrough(task.status == "Done")
                        .foregroundColor(task.status == "Done" ? .gray : .primary)

                    Text(categorySubtext)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                    Text(dueDateText)
                        .font(.system(size: 13))
                        .foregroundColor(task.status == "Overdue" ? .red : .secondary)
                }

                Spacer()

                StatusBadgeView(status: task.status ?? "Pending")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
}
