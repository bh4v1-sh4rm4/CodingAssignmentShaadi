//
//  AssignmentShaadiComApp.swift
//  AssignmentShaadiCom
//
//  App entry point. Creates the Core Data stack and ViewModel,
//  then passes them down to ContentView via dependency injection.
//

import SwiftUI
import CoreData

@main
struct AssignmentShaadiComApp: App {

    let persistenceController = PersistenceController.shared

    @StateObject private var viewModel: MatchListViewModel

    init() {
        let context = PersistenceController.shared.container.viewContext
        _viewModel = StateObject(wrappedValue: MatchListViewModel(context: context))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
