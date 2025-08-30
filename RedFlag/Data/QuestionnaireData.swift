//
//  QuestionnaireData.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import Foundation

struct Question: Identifiable, Codable {
    let id: String
    let text: String
    let options: [AnswerOption]
    let category: QuestionCategory
    let weight: Double // How much this question affects the overall score
}

struct AnswerOption: Identifiable, Codable {
    let id: String
    let text: String
    let score: Int // 0 = best, 3 = worst (red flag)
}

enum QuestionCategory: String, CaseIterable, Codable {
    case communication = "Communication"
    case respect = "Respect"
    case trust = "Trust"
    case emotional = "Emotional Health"
    case boundaries = "Boundaries"
    case control = "Control"
    case general = "General"
}

class QuestionnaireData {
    static let shared = QuestionnaireData()

    private init() {}

    let questions: [Question] = [
        Question(
            id: "situation",
            text: "What is your current situation?",
            options: [
                AnswerOption(id: "just_started", text: "Just started talking", score: 0),
                AnswerOption(id: "in_relationship", text: "In a relationship", score: 0),
                AnswerOption(id: "complicated", text: "It's complicated", score: 1),
                AnswerOption(id: "other", text: "Other", score: 0)
            ],
            category: .general,
            weight: 0.5
        ),
        Question(
            id: "response_time",
            text: "How often does your partner take hours/days to respond, then act like nothing happened?",
            options: [
                AnswerOption(id: "never", text: "Never", score: 0),
                AnswerOption(id: "sometimes", text: "Sometimes", score: 1),
                AnswerOption(id: "often", text: "Pretty often", score: 2),
                AnswerOption(id: "always", text: "All the time", score: 3)
            ],
            category: .communication,
            weight: 1.0
        ),
        Question(
            id: "respect_boundaries",
            text: "How does your partner react when you set boundaries?",
            options: [
                AnswerOption(id: "respects", text: "Respects them completely", score: 0),
                AnswerOption(id: "mostly_respects", text: "Usually respects them", score: 1),
                AnswerOption(id: "pushes_back", text: "Often pushes back or argues", score: 2),
                AnswerOption(id: "ignores", text: "Completely ignores them", score: 3)
            ],
            category: .boundaries,
            weight: 1.2
        ),
        Question(
            id: "jealousy_control",
            text: "Does your partner get jealous or try to control who you spend time with?",
            options: [
                AnswerOption(id: "never", text: "Never", score: 0),
                AnswerOption(id: "rarely", text: "Rarely", score: 1),
                AnswerOption(id: "sometimes", text: "Sometimes", score: 2),
                AnswerOption(id: "frequently", text: "Frequently", score: 3)
            ],
            category: .control,
            weight: 1.3
        ),
        Question(
            id: "emotional_support",
            text: "When you're upset or stressed, how does your partner typically respond?",
            options: [
                AnswerOption(id: "supportive", text: "Very supportive and understanding", score: 0),
                AnswerOption(id: "tries_help", text: "Tries to help but sometimes misses the mark", score: 1),
                AnswerOption(id: "dismissive", text: "Often dismissive or makes it about them", score: 2),
                AnswerOption(id: "angry", text: "Gets angry or blames me", score: 3)
            ],
            category: .emotional,
            weight: 1.1
        ),
        Question(
            id: "trust_honesty",
            text: "How honest is your partner with you?",
            options: [
                AnswerOption(id: "completely", text: "Completely honest", score: 0),
                AnswerOption(id: "mostly", text: "Mostly honest", score: 1),
                AnswerOption(id: "white_lies", text: "Tells white lies sometimes", score: 2),
                AnswerOption(id: "often_lies", text: "Often lies or hides things", score: 3)
            ],
            category: .trust,
            weight: 1.2
        )
    ]

    func calculateResults(answers: [String: Int]) -> (score: Double, riskLevel: RiskLevel, keyFindings: [String], recommendations: [String]) {
        var totalScore: Double = 0
        var totalWeight: Double = 0
        var categoryScores: [QuestionCategory: (score: Double, weight: Double)] = [:]

        // Calculate weighted scores
        for question in questions {
            if let answerIndex = answers[question.id],
               answerIndex < question.options.count {
                let answerScore = Double(question.options[answerIndex].score)
                let weightedScore = answerScore * question.weight

                totalScore += weightedScore
                totalWeight += question.weight

                // Track category scores
                let currentCategory = categoryScores[question.category] ?? (score: 0, weight: 0)
                categoryScores[question.category] = (
                    score: currentCategory.score + weightedScore,
                    weight: currentCategory.weight + question.weight
                )
            }
        }

        // Calculate overall percentage (0-100)
        let overallScore = totalWeight > 0 ? (totalScore / (totalWeight * 3)) * 100 : 0

        // Determine risk level
        let riskLevel: RiskLevel
        switch overallScore {
        case 0..<25:
            riskLevel = .low
        case 25..<50:
            riskLevel = .moderate
        case 50..<75:
            riskLevel = .high
        default:
            riskLevel = .severe
        }

        // Generate key findings and recommendations
        let keyFindings = generateKeyFindings(categoryScores: categoryScores, overallScore: overallScore)
        let recommendations = generateRecommendations(riskLevel: riskLevel, categoryScores: categoryScores)

        return (overallScore, riskLevel, keyFindings, recommendations)
    }

    private func generateKeyFindings(categoryScores: [QuestionCategory: (score: Double, weight: Double)], overallScore: Double) -> [String] {
        var findings: [String] = []

        // Overall assessment
        switch overallScore {
        case 0..<25:
            findings.append("Your relationship shows mostly healthy patterns")
        case 25..<50:
            findings.append("Some concerning patterns detected that deserve attention")
        case 50..<75:
            findings.append("Multiple red flags identified - serious concerns present")
        default:
            findings.append("Severe red flags detected - immediate attention needed")
        }

        // Category-specific findings
        for (category, data) in categoryScores {
            let categoryPercentage = data.weight > 0 ? (data.score / (data.weight * 3)) * 100 : 0

            if categoryPercentage > 60 {
                switch category {
                case .communication:
                    findings.append("Communication issues are a major concern")
                case .respect:
                    findings.append("Respect boundaries are frequently crossed")
                case .trust:
                    findings.append("Trust issues are significantly impacting the relationship")
                case .emotional:
                    findings.append("Emotional support and validation are lacking")
                case .boundaries:
                    findings.append("Personal boundaries are not being respected")
                case .control:
                    findings.append("Controlling behaviors are present")
                case .general:
                    findings.append("General relationship dynamics need attention")
                }
            }
        }

        return findings
    }

    private func generateRecommendations(riskLevel: RiskLevel, categoryScores: [QuestionCategory: (score: Double, weight: Double)]) -> [String] {
        var recommendations: [String] = []

        switch riskLevel {
        case .low:
            recommendations.append("Continue nurturing your healthy relationship patterns")
            recommendations.append("Keep open communication channels active")
        case .moderate:
            recommendations.append("Consider couples counseling to address emerging issues")
            recommendations.append("Have honest conversations about concerning behaviors")
        case .high:
            recommendations.append("Seek professional guidance immediately")
            recommendations.append("Consider whether this relationship is healthy for you")
            recommendations.append("Reach out to trusted friends or family for support")
        case .severe:
            recommendations.append("Your safety may be at risk - consider seeking help")
            recommendations.append("Contact domestic violence resources if needed")
            recommendations.append("Develop a safety plan with professional help")
        }

        // Category-specific recommendations
        for (category, data) in categoryScores {
            let categoryPercentage = data.weight > 0 ? (data.score / (data.weight * 3)) * 100 : 0

            if categoryPercentage > 50 {
                switch category {
                case .communication:
                    recommendations.append("Work on establishing healthy communication patterns")
                case .boundaries:
                    recommendations.append("Practice setting and maintaining clear boundaries")
                case .control:
                    recommendations.append("Address controlling behaviors - they often escalate")
                case .trust:
                    recommendations.append("Rebuild trust through transparency and consistency")
                default:
                    break
                }
            }
        }

        return recommendations
    }
}