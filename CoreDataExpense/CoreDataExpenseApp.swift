//
//  CoreDataExpenseApp.swift
//  CoreDataExpense
//
//  Created by Arvind Kumar on 26/11/25.
//

import SwiftUI
import CoreData

@main
struct CoreDataExpenseApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
