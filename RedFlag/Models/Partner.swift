//
//  Partner.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import Foundation
import SwiftData

@Model
final class Partner {
    var id: UUID
    var name: String
    var createdAt: Date

    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \QuestionnaireResult.partner) var questionnaireResults: [QuestionnaireResult] = []

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
    }
}