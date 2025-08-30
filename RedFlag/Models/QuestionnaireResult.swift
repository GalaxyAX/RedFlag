//
//  QuestionnaireResult.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import Foundation
import SwiftData

@Model
final class QuestionnaireResult {
    var id: UUID
    var createdAt: Date
    var answers: [String: Int] // Question ID to answer index mapping
    var overallScore: Double
    var riskLevel: RiskLevel
    var keyFindings: [String]
    var recommendations: [String]

    // Relationships
    var user: User?
    var partner: Partner?

    init(answers: [String: Int], overallScore: Double, riskLevel: RiskLevel, keyFindings: [String], recommendations: [String]) {
        self.id = UUID()
        self.createdAt = Date()
        self.answers = answers
        self.overallScore = overallScore
        self.riskLevel = riskLevel
        self.keyFindings = keyFindings
        self.recommendations = recommendations
    }
}

enum RiskLevel: String, CaseIterable, Codable {
    case low = "Low Risk"
    case moderate = "Moderate Risk"
    case high = "High Risk"
    case severe = "Severe Risk"

    var color: String {
        switch self {
        case .low: return "green"
        case .moderate: return "yellow"
        case .high: return "orange"
        case .severe: return "red"
        }
    }
}