//
//  User.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import Foundation
import SwiftData

@Model
final class User {
    var id: UUID
    var name: String
    var createdAt: Date
    var hasCompletedOnboarding: Bool

    // Relationships
    @Relationship(deleteRule: .cascade) var questionnaireResults: [QuestionnaireResult] = []
    @Relationship(deleteRule: .cascade) var events: [Event] = []

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.hasCompletedOnboarding = false
    }
}