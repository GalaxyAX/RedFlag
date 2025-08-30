//
//  RedFlagApp.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

@main
struct RedFlagApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            Partner.self,
            QuestionnaireResult.self,
            Event.self,
            Article.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
