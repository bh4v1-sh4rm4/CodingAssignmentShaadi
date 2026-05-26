//
//  Persistence.swift
//  AssignmentShaadiCom
//
//  Manages the Core Data stack via NSPersistentContainer.
//  Provides a `shared` instance for production and a `preview` instance
//  (in-memory) for SwiftUI Previews with sample data.
//

import CoreData

struct PersistenceController {

    // MARK: - Shared Instance (Production)
    static let shared = PersistenceController()

    // MARK: - Preview Instance (In-Memory with Sample Data)
    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        let sampleNames = [
            "Leanne Graham", "Ervin Howell", "Clementine Bauch",
            "Patricia Lebsack", "Chelsey Dietrich", "Mrs. Dennis Schulist",
            "Kurtis Weissnat", "Nicholas Runolfsdottir", "Glenna Reichert",
            "Clementina DuBuque"
        ]
        let sampleCities = [
            "Gwenborough", "Wisokyburgh", "McKenziehaven",
            "South Elvis", "Roscoeview", "South Christy",
            "Howemouth", "Aliyaview", "Bartholomebury", "Lebsackbury"
        ]
        let sampleCompanies = [
            "Romaguera-Crona", "Deckow-Crist", "Romaguera-Jacobson",
            "Robel-Corkery", "Keebler LLC", "Considine-Lockman",
            "Johns Group", "Abernathy Group", "Yost and Sons", "Hoeger LLC"
        ]

        for i in 0..<10 {
            let profile = MatchProfile(context: viewContext)
            profile.id = Int64(i + 1)
            profile.name = sampleNames[i]
            profile.email = "\(sampleNames[i].lowercased().replacingOccurrences(of: " ", with: "."))@example.com"
            profile.phone = "555-010\(i)"
            profile.city = sampleCities[i]
            profile.companyName = sampleCompanies[i]
            profile.website = "example\(i + 1).org"
            profile.matchStatus = [0, 0, 0, 1, 2, 0, 0, 1, 0, 2][i]
        }

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "AssignmentShaadiCom")

        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        // In-memory changes win over store conflicts (needed for upsert with unique constraints)
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
