//
//  ResultsView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData
import Charts

struct ResultsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager
    @State private var showingMainApp = false

    let answers: [String: Int]
    let partnerName: String
    let isFirstTime: Bool

    @State private var calculatedResults: (score: Double, riskLevel: RiskLevel, keyFindings: [String], recommendations: [String])?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if let results = calculatedResults {
                        // Header
                        VStack(spacing: 16) {
                            Image(systemName: "chart.pie.fill")
                                .font(.system(size: 60))
                                .foregroundColor(colorForRiskLevel(results.riskLevel))

                            Text("Assessment Results")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Text("for \(partnerName)")
                                .font(.title2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top)

                        // Overall Score Card
                        VStack(spacing: 16) {
                            Text("Overall Risk Level")
                                .font(.headline)

                            ZStack {
                                Circle()
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 12)
                                    .frame(width: 120, height: 120)

                                Circle()
                                    .trim(from: 0, to: results.score / 100)
                                    .stroke(colorForRiskLevel(results.riskLevel), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                    .frame(width: 120, height: 120)
                                    .rotationEffect(.degrees(-90))

                                VStack {
                                    Text("\(Int(results.score))%")
                                        .font(.title)
                                        .fontWeight(.bold)
                                    Text(results.riskLevel.rawValue)
                                        .font(.caption)
                                        .foregroundColor(colorForRiskLevel(results.riskLevel))
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.gray.opacity(0.1))
                        )

                        // Key Findings
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Key Findings")
                                .font(.headline)

                            ForEach(results.keyFindings, id: \.self) { finding in
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundColor(.orange)
                                        .font(.system(size: 16))

                                    Text(finding)
                                        .font(.body)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.orange.opacity(0.1))
                        )

                        // Recommendations
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recommendations")
                                .font(.headline)

                            ForEach(results.recommendations, id: \.self) { recommendation in
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(.blue)
                                        .font(.system(size: 16))

                                    Text(recommendation)
                                        .font(.body)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.blue.opacity(0.1))
                        )

                        // Category Breakdown Chart
                        CategoryBreakdownView(answers: answers)

                        // Action Button
                        Button(action: {
                            saveResultsAndProceed()
                        }) {
                            Text(isFirstTime ? "Continue to App" : "Save Results")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(12)
                        }
                        .padding(.top)
                    }
                }
                .padding()
            }
            .navigationTitle("Results")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(isFirstTime)
        }
        .navigationDestination(isPresented: $showingMainApp) {
            MainTabView()
        }
        .onAppear {
            calculateResults()
        }
    }

    private func calculateResults() {
        calculatedResults = QuestionnaireData.shared.calculateResults(answers: answers)
    }

    private func colorForRiskLevel(_ riskLevel: RiskLevel) -> Color {
        switch riskLevel {
        case .low: return .green
        case .moderate: return .yellow
        case .high: return .orange
        case .severe: return .red
        }
    }

    private func saveResultsAndProceed() {
        guard let results = calculatedResults else { return }

        // Get current user
        let userDescriptor = FetchDescriptor<User>()

        do {
            let users = try modelContext.fetch(userDescriptor)
            guard let currentUser = users.first else { return }

            // Get or create partner
            let partnerDescriptor = FetchDescriptor<Partner>(
                predicate: #Predicate<Partner> { partner in
                    partner.name == partnerName
                }
            )

            let partners = try modelContext.fetch(partnerDescriptor)
            let partner = partners.first ?? Partner(name: partnerName)

            if partners.isEmpty {
                modelContext.insert(partner)
            }

            // Create questionnaire result
            let questionnaireResult = QuestionnaireResult(
                answers: answers,
                overallScore: results.score,
                riskLevel: results.riskLevel,
                keyFindings: results.keyFindings,
                recommendations: results.recommendations
            )

            questionnaireResult.user = currentUser
            questionnaireResult.partner = partner

            modelContext.insert(questionnaireResult)

            // Mark onboarding as complete if first time
            if isFirstTime {
                appStateManager.completeOnboarding(modelContext: modelContext)
            }

            try modelContext.save()

            if isFirstTime {
                showingMainApp = true
            } else {
                // Navigate back to home or previous view
            }

        } catch {
            print("Failed to save results: \(error)")
        }
    }
}

// MARK: - Category Breakdown View
struct CategoryBreakdownView: View {
    let answers: [String: Int]

    private var categoryScores: [(category: QuestionCategory, score: Double)] {
        var scores: [QuestionCategory: (totalScore: Double, totalWeight: Double)] = [:]

        for question in QuestionnaireData.shared.questions {
            if let answerIndex = answers[question.id],
               answerIndex < question.options.count {
                let answerScore = Double(question.options[answerIndex].score)
                let weightedScore = answerScore * question.weight

                let current = scores[question.category] ?? (totalScore: 0, totalWeight: 0)
                scores[question.category] = (
                    totalScore: current.totalScore + weightedScore,
                    totalWeight: current.totalWeight + question.weight
                )
            }
        }

        return scores.compactMap { category, data in
            let percentage = data.totalWeight > 0 ? (data.totalScore / (data.totalWeight * 3)) * 100 : 0
            return (category: category, score: percentage)
        }.sorted { $0.score > $1.score }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category Breakdown")
                .font(.headline)

            VStack(spacing: 12) {
                ForEach(categoryScores, id: \.category) { item in
                    HStack {
                        Text(item.category.rawValue)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer()

                        Text("\(Int(item.score))%")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(colorForScore(item.score))
                    }

                    ProgressView(value: item.score / 100)
                        .progressViewStyle(LinearProgressViewStyle(tint: colorForScore(item.score)))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.gray.opacity(0.1))
        )
    }

    private func colorForScore(_ score: Double) -> Color {
        switch score {
        case 0..<25: return .green
        case 25..<50: return .yellow
        case 50..<75: return .orange
        default: return .red
        }
    }
}

#Preview {
    ResultsView(answers: [:], partnerName: "Alex", isFirstTime: true)
        .modelContainer(for: User.self, inMemory: true)
}