//
//  SettingsView.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  User preferences and data-management screen. Exposes dark mode,
//  notification and default-priority preferences, CSV export of tasks,
//  bulk clear of completed tasks, and version/group info.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: TaskViewModel
    @EnvironmentObject var settingsVM: SettingsViewModel
    @State private var showExportSheet = false
    @State private var showClearConfirm = false
    @State private var showBackupAlert = false
    @State private var csvContent = ""

    var body: some View {
        NavigationStack {
            List {
                // GENERAL
                Section(header: Text("GENERAL")) {
                    Toggle("Dark Mode", isOn: $settingsVM.darkMode)

                    Toggle("Notifications", isOn: $settingsVM.notificationsEnabled)

                    NavigationLink {
                        DefaultPriorityPicker(selected: $settingsVM.defaultPriority)
                    } label: {
                        HStack {
                            Text("Default Priority")
                            Spacer()
                            Text(settingsVM.defaultPriority)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                // DATA
                Section(header: Text("DATA")) {
                    Button(action: {
                        csvContent = settingsVM.exportCSV(tasks: viewModel.tasks)
                        showExportSheet = true
                    }) {
                        HStack {
                            Text("Export Tasks (CSV)")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.system(size: 14))
                        }
                    }

                    Button(action: { showBackupAlert = true }) {
                        HStack {
                            Text("Backup to Cloud")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.system(size: 14))
                        }
                    }

                    Button(action: { showClearConfirm = true }) {
                        HStack {
                            Text("Clear Completed")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.system(size: 14))
                        }
                    }
                }

                // ABOUT
                Section(header: Text("ABOUT")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Group")
                        Spacer()
                        Text("Group 2")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Course")
                        Spacer()
                        Text("COMP3097 - W26")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Clear Completed Tasks?", isPresented: $showClearConfirm) {
                Button("Clear", role: .destructive) {
                    viewModel.clearCompleted()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently remove all completed tasks.")
            }
            .alert("Backup", isPresented: $showBackupAlert) {
                Button("OK") {}
            } message: {
                Text("Cloud backup feature coming soon in a future update.")
            }
            .sheet(isPresented: $showExportSheet) {
                ShareSheet(activityItems: [csvContent])
            }
        }
    }
}

struct DefaultPriorityPicker: View {
    @Binding var selected: String
    @Environment(\.dismiss) var dismiss
    let options = ["Low", "Medium", "High"]

    var body: some View {
        List {
            ForEach(options, id: \.self) { option in
                HStack {
                    Text(option)
                    Spacer()
                    if selected == option {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selected = option
                    dismiss()
                }
            }
        }
        .navigationTitle("Default Priority")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
