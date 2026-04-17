//
//  Persistence.swift
//  TaskMaster Pro
//
//  COMP3097 - Mobile Application Development II
//  Group 2:
//    Samin Qureshi       (101534641)
//    Pierre-Anthony Eid  (101529840)
//    Soman Ahmad         (100974825)
//
//  Owns the Core Data stack and provides seed data for first launch.
//  The data model defines three entities:
//    - TaskEntity     : one user task (title, category, due date, etc.)
//    - SubtaskEntity  : a child item belonging to a Checklist-type task
//    - CategoryEntity : a coloured category such as Work, School, Personal
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        // Load the compiled .xcdatamodeld resource named "TaskMasterPro".
        container = NSPersistentContainer(name: "TaskMasterPro")
        if inMemory {
            // Route the SQLite store to /dev/null for unit tests so nothing
            // is persisted between test runs.
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        // Pick up changes saved on background contexts automatically and
        // prefer in-memory edits when resolving conflicts on save.
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        seedDefaultCategories(context: container.viewContext)
    }

    // Inserts the four built-in categories the first time the app is run.
    // Guarded by a count check so repeated launches don't duplicate them.
    private func seedDefaultCategories(context: NSManagedObjectContext) {
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        let count = (try? context.count(for: request)) ?? 0
        guard count == 0 else { return }

        let defaults = [
            ("Personal", "#007AFF"),
            ("Work", "#FF9500"),
            ("School", "#34C759"),
            ("Finance", "#FF3B30")
        ]

        for (name, color) in defaults {
            let cat = CategoryEntity(context: context)
            cat.id = UUID()
            cat.name = name
            cat.colorHex = color
            cat.isBuiltIn = true
        }

        try? context.save()
    }

    // Inserts five illustrative tasks covering every task type (Standard,
    // Checklist, Timed) and every status (Pending, In Progress, Done,
    // Overdue). Only runs when the task store is empty so the demo data
    // never clobbers real user input.
    static func seedDummyTasks(context: NSManagedObjectContext) {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        let count = (try? context.count(for: request)) ?? 0
        guard count == 0 else { return }

        let calendar = Calendar.current
        let now = Date()

        // Task 1: Buy groceries - Done
        let t1 = TaskEntity(context: context)
        t1.id = UUID()
        t1.title = "Buy groceries"
        t1.taskDescription = "Get milk, eggs, bread, and vegetables from the store"
        t1.category = "Personal"
        t1.dueDate = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: now)
        t1.creationDate = calendar.date(byAdding: .day, value: -2, to: now)
        t1.priority = "Low"
        t1.status = "Done"
        t1.taskType = "Standard"
        t1.reminderTime = "30 min before"

        // Task 2: Submit lab report - In Progress (Checklist)
        let t2 = TaskEntity(context: context)
        t2.id = UUID()
        t2.title = "Submit lab report"
        t2.taskDescription = "COMP3097 lab report on Core Data implementation"
        t2.category = "School"
        t2.dueDate = calendar.date(bySettingHour: 23, minute: 59, second: 0, of: now)
        t2.creationDate = calendar.date(byAdding: .day, value: -5, to: now)
        t2.priority = "High"
        t2.status = "In Progress"
        t2.taskType = "Checklist"
        t2.reminderTime = "1 hour before"

        let subtasks2 = [
            ("Write introduction", true),
            ("Complete data analysis", true),
            ("Create charts", false),
            ("Write conclusion", false)
        ]
        for (i, (title, done)) in subtasks2.enumerated() {
            let sub = SubtaskEntity(context: context)
            sub.id = UUID()
            sub.title = title
            sub.isCompleted = done
            sub.sortOrder = Int32(i)
            sub.task = t2
        }

        // Task 3: Team meeting prep - Pending
        let t3 = TaskEntity(context: context)
        t3.id = UUID()
        t3.title = "Team meeting prep"
        t3.taskDescription = "Prepare slides and agenda for the project meeting"
        t3.category = "Work"
        t3.dueDate = calendar.date(bySettingHour: 15, minute: 0, second: 0, of: now)
        t3.creationDate = calendar.date(byAdding: .day, value: -1, to: now)
        t3.priority = "Medium"
        t3.status = "Pending"
        t3.taskType = "Standard"
        t3.reminderTime = "30 min before"

        // Task 4: Pay electricity bill - Overdue
        let t4 = TaskEntity(context: context)
        t4.id = UUID()
        t4.title = "Pay electricity bill"
        t4.taskDescription = "Pay the monthly electricity bill online"
        t4.category = "Personal"
        t4.dueDate = calendar.date(byAdding: .day, value: -1, to: now)
        t4.creationDate = calendar.date(byAdding: .day, value: -7, to: now)
        t4.priority = "High"
        t4.status = "Overdue"
        t4.taskType = "Standard"
        t4.reminderTime = "1 day before"

        // Task 5: Read Chapter 5 - Pending
        let t5 = TaskEntity(context: context)
        t5.id = UUID()
        t5.title = "Read Chapter 5"
        t5.taskDescription = "Read Chapter 5 of the iOS development textbook"
        t5.category = "School"
        t5.dueDate = calendar.date(byAdding: .day, value: 1, to: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: now)!)
        t5.creationDate = calendar.date(byAdding: .day, value: -3, to: now)
        t5.priority = "Low"
        t5.status = "Pending"
        t5.taskType = "Timed"
        t5.timedDuration = 45
        t5.reminderTime = "15 min before"

        try? context.save()
    }
}
