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

        // Name / colour-hex pairs for the four built-in categories. Colours
        // roughly follow Apple's system palette so they remain legible in
        // both light and dark modes.
        let defaults = [
            ("Personal", "#007AFF"),
            ("Work",     "#FF9500"),
            ("School",   "#34C759"),
            ("Finance",  "#FF3B30")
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
}
