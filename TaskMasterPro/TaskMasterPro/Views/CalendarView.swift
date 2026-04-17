//
//  CalendarView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Monthly calendar screen. Lays out a 7-column grid of day cells with a
//  coloured dot indicating the most urgent task on each day, and lists
//  the selected day's tasks beneath the grid.
//

import SwiftUI

struct CalendarTabView: View {
    @ObservedObject var viewModel: TaskViewModel
    @State private var selectedDate = Date()
    @State private var displayedMonth = Date()
    @State private var selectedTask: TaskEntity?
    @State private var showingDetail = false

    private let calendar = Calendar.current
    private let daysOfWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Month Navigation
                HStack {
                    Button(action: { changeMonth(by: -1) }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.blue)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    Spacer()
                    Text(monthYearString(displayedMonth))
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                    Button(action: { changeMonth(by: 1) }) {
                        Image(systemName: "chevron.right")
                            .foregroundColor(.blue)
                            .font(.system(size: 18, weight: .semibold))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                // Day of Week Headers
                HStack(spacing: 0) {
                    ForEach(daysOfWeek, id: \.self) { day in
                        Text(day)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 8)

                // Calendar Grid
                let days = daysInMonth()
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    ForEach(days, id: \.self) { date in
                        if let date = date {
                            DayCellView(
                                date: date,
                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                isToday: calendar.isDateInToday(date),
                                dotColor: dotColorForDate(date)
                            )
                            .onTapGesture {
                                selectedDate = date
                            }
                        } else {
                            Text("")
                                .frame(height: 40)
                        }
                    }
                }
                .padding(.horizontal, 8)

                Divider()
                    .padding(.vertical, 12)

                // Tasks for selected date
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tasks for \(selectedDateString)")
                        .font(.system(size: 17, weight: .bold))
                        .padding(.horizontal, 16)

                    let tasksForDay = viewModel.tasksForDate(selectedDate)
                    if tasksForDay.isEmpty {
                        HStack {
                            Spacer()
                            Text("No tasks for this date")
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 20)
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(tasksForDay, id: \.id) { task in
                                    CalendarTaskRow(task: task)
                                        .onTapGesture {
                                            selectedTask = task
                                            showingDetail = true
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }

                Spacer()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Calendar View")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingDetail) {
                if let task = selectedTask {
                    TaskDetailView(task: task, viewModel: viewModel)
                }
            }
        }
    }

    // MARK: - Helpers

    private var selectedDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: selectedDate)
    }

    private func monthYearString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }

    private func changeMonth(by value: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newMonth
        }
    }

    private func daysInMonth() -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))
        else { return [] }

        let weekday = calendar.component(.weekday, from: firstDay) - 1

        var days: [Date?] = Array(repeating: nil, count: weekday)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        return days
    }

    private func dotColorForDate(_ date: Date) -> Color? {
        let tasksForDay = viewModel.tasksForDate(date)
        guard !tasksForDay.isEmpty else { return nil }

        if tasksForDay.contains(where: { $0.status == "Overdue" }) { return .red }
        if tasksForDay.contains(where: { $0.status == "In Progress" }) { return .blue }
        if tasksForDay.contains(where: { $0.priority == "High" }) { return .red }
        if tasksForDay.contains(where: { $0.priority == "Medium" }) { return .orange }
        return .green
    }
}

struct DayCellView: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let dotColor: Color?

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                if isSelected || isToday {
                    Circle()
                        .fill(isSelected ? Color.blue : Color.blue.opacity(0.15))
                        .frame(width: 34, height: 34)
                }
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: 16, weight: isToday ? .bold : .regular))
                    .foregroundColor(isSelected ? .white : (isToday ? .blue : .primary))
            }
            .frame(height: 34)

            if let color = dotColor {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
            } else {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 6, height: 6)
            }
        }
        .frame(height: 44)
    }
}

struct CalendarTaskRow: View {
    let task: TaskEntity

    var timeString: String {
        guard let date = task.dueDate else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    var priorityColor: Color {
        switch task.priority {
        case "High": return .red
        case "Medium": return .orange
        case "Low": return .green
        default: return .gray
        }
    }

    var body: some View {
        HStack {
            Rectangle()
                .fill(priorityColor)
                .frame(width: 4)
                .cornerRadius(2)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title ?? "Untitled")
                    .font(.system(size: 16, weight: .semibold))
                Text(timeString)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            .padding(.leading, 8)

            Spacer()

            StatusBadgeView(status: task.status ?? "Pending")
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}
