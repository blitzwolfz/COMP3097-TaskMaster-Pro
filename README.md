# TaskMaster Pro

TaskMaster Pro is an iOS task management application built with Swift and SwiftUI for the COMP3097 Mobile Application Development II course at George Brown College (Winter 2026).

## Group 2

| Name | Student ID |
|------|------------|
| Samin Qureshi | 101534641 |
| Pierre-Anthony Eid | 101529840 |
| Soman Ahmad | 100974825 |

## About

The app provides structured task management with support for three task types (Standard, Checklist, and Timed), priority-based categorization, calendar integration, and automatic overdue detection. All data is stored locally on device using Core Data.

## Features

- Create, edit, and delete tasks with title, description, category, due date, priority, and task type
- Three task types: Standard (single item), Checklist (with subtasks), and Timed (with estimated duration)
- Priority system with three tiers: Low, Medium, and High
- Pre-built categories (Personal, Work, School, Finance)
- Category-based filtering and keyword search
- Monthly calendar view with color-coded task indicators
- Automatic overdue detection for past-due tasks
- Dark mode support
- CSV export for task data backup
- Configurable default priority and notification preferences
- Persistent local storage via Core Data
- Live keyword search across task titles and descriptions

## Technology Stack

- Language: Swift 5+
- UI Framework: SwiftUI
- Data Persistence: Core Data (SQLite-backed)
- Architecture: MVVM (Model-View-ViewModel)
- Minimum Deployment Target: iOS 16.0
- IDE: Xcode 15+

## Project Structure

```
TaskMasterPro/
  TaskMasterProApp.swift          App entry point and launch screen logic
  ContentView.swift               Tab-based navigation (Home, Add, Calendar, Settings)
  Models/
    Persistence.swift             Core Data stack and seed data
    TaskMasterPro.xcdatamodeld    Core Data schema (TaskEntity, SubtaskEntity, CategoryEntity)
  ViewModels/
    TaskViewModel.swift           Task CRUD, filtering, overdue detection
    SettingsViewModel.swift       User preferences and CSV export
  Views/
    LaunchScreenView.swift        Branded splash screen
    HomeView.swift                Main task list with category filters
    AddTaskView.swift             Task creation and editing form
    TaskDetailView.swift          Single task view with subtask management
    CalendarView.swift            Monthly calendar with daily task breakdown
    SettingsView.swift            App preferences, data management, about info
    Components/
      TaskCardView.swift          Individual task card for list display
      FilterChipView.swift        Horizontal category filter buttons
      StatusBadgeView.swift       Color-coded status labels (Done, Pending, Overdue, In Progress)
```

## How to Build

1. Open `TaskMasterPro/TaskMasterPro.xcodeproj` in Xcode 15 or later
2. Select an iPhone simulator or physical device running iOS 16+
3. Press Cmd+R to build and run

The app ships with the four default categories pre-seeded and starts with an empty task list — all tasks are created by the user. No external dependencies or package managers are required.

## Screens

1. **Launch Screen** - Splash screen with app icon and tagline
2. **Home** - Scrollable task list with category filter chips and daily summary
3. **Add Task** - Form for creating tasks with all metadata fields and subtask support
4. **Task Detail** - Full task view with subtask checkboxes and action buttons (complete, edit, delete)
5. **Calendar** - Monthly grid view with colored dots per date and task list for selected day
6. **Settings** - Dark mode toggle, notification toggle, default priority picker, CSV export, clear completed tasks, app version and group info
