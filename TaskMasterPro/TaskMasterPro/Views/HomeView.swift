import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: TaskViewModel
    @State private var selectedTask: TaskEntity?
    @State private var showingDetail = false

    let filterOptions = ["All", "Personal", "Work", "School", "Finance"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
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
                        Text("Tap + to create a new task")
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
