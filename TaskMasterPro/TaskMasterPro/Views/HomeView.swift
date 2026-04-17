//
//  HomeView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Primary task list screen. Shows category filter chips, a per-day
//  summary line, and the currently-filtered tasks. Tapping a task opens
//  its full detail sheet.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: TaskViewModel
    @State private var selectedTask: TaskEntity?
    @State private var showingDetail = false

    let filterOptions = ["All", "Personal", "Work", "School", "Finance"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Keyword search bar. Updates the view model's searchText,
                // which drives the `filteredTasks` computed property.
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search tasks...", text: $viewModel.searchText)
                        .textFieldStyle(.plain)
                    if !viewModel.searchText.isEmpty {
                        Button(action: { viewModel.searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(10)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(10)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Filter Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(filterOptions, id: \.self) { option in
                            FilterChipView(
                                title: option,
                                isSelected: viewModel.selectedCategory == option
                            ) {
                                viewModel.selectedCategory = option
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }

                // Summary bar
                HStack {
                    Text("Today: \(viewModel.todayTaskCount) tasks · \(viewModel.todayDoneCount) done · \(viewModel.todayOverdueCount) overdue")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

                // Task List
                if viewModel.filteredTasks.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "checklist")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("No tasks found")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.gray)
                        Text("Switch to the Add tab to create a new task")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(viewModel.filteredTasks, id: \.id) { task in
                                TaskCardView(task: task, viewModel: viewModel)
                                    .onTapGesture {
                                        selectedTask = task
                                        showingDetail = true
                                    }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 80)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("TaskMaster Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("TaskMaster Pro")
                        .font(.system(size: 18, weight: .bold))
                }
            }
            .sheet(isPresented: $showingDetail) {
                if let task = selectedTask {
                    TaskDetailView(task: task, viewModel: viewModel)
                }
            }
            .onAppear {
                viewModel.fetchTasks()
            }
        }
    }
}
