//
//  ContentView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData
import Foundation

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var appStateManager = AppStateManager()

    var body: some View {
        Group {
            if appStateManager.isFirstLaunch {
                GreetingView()
            } else if appStateManager.hasCompletedFirstQuestionnaire {
                MainTabView()
            } else {
                QuestionnaireView(isFirstTime: true)
            }
        }
        .onAppear {
            appStateManager.checkAppState(modelContext: modelContext)
        }
        .environment(appStateManager)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: User.self, inMemory: true)
}
