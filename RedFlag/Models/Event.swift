//
//  Event.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import Foundation
import SwiftData

@Model
final class Event {
    var id: UUID
    var title: String
    var eventDescription: String
    var eventType: EventType
    var createdAt: Date
    var eventDate: Date
    var severity: EventSeverity
    var notes: String

    // Relationships
    var user: User?

    init(title: String, description: String, eventType: EventType, eventDate: Date, severity: EventSeverity, notes: String = "") {
        self.id = UUID()
        self.title = title
        self.eventDescription = description
        self.eventType = eventType
        self.createdAt = Date()
        self.eventDate = eventDate
        self.severity = severity
        self.notes = notes
    }
}

enum EventType: String, CaseIterable, Codable {
    case communication = "Communication Issue"
    case trust = "Trust Issue"
    case respect = "Respect Issue"
    case emotional = "Emotional Issue"
    case physical = "Physical Issue"
    case financial = "Financial Issue"
    case social = "Social Issue"
    case other = "Other"
}

enum EventSeverity: String, CaseIterable, Codable {
    case minor = "Minor"
    case moderate = "Moderate"
    case major = "Major"
    case severe = "Severe"

    var color: String {
        switch self {
        case .minor: return "green"
        case .moderate: return "yellow"
        case .major: return "orange"
        case .severe: return "red"
        }
    }
}