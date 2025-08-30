//
//  HomeView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager
    @Query(sort: \QuestionnaireResult.createdAt, order: .reverse) private var questionnaireResults: [QuestionnaireResult]
    @State private var showingNewQuestionnaire = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome Header
                    VStack(spacing: 8) {
                        Text("Welcome back, \(appStateManager.currentUser?.name ?? "User")")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Track your relationship health over time")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)

                    // Quick Stats
                    if !questionnaireResults.isEmpty {
                        QuickStatsView(results: questionnaireResults)
                    }

                    // Recent Results
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Recent Assessments")
                                .font(.headline)
                            Spacer()
                            if !questionnaireResults.isEmpty {
                                Button("View All") {
                                    // Navigate to all results
                                }
                                .font(.caption)
                                .foregroundColor(.red)
                            }
                        }

                        if questionnaireResults.isEmpty {
                            EmptyStateView()
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(questionnaireResults.prefix(5)) { result in
                                    ResultCardView(result: result)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("RedFlag")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingNewQuestionnaire = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewQuestionnaire) {
            NavigationStack {
                QuestionnaireView(isFirstTime: false)
            }
        }
    }
}

// MARK: - Quick Stats View
struct QuickStatsView: View {
    let results: [QuestionnaireResult]

    private var latestResult: QuestionnaireResult? {
        results.first
    }

    private var averageScore: Double {
        guard !results.isEmpty else { return 0 }
        let totalScore = results.reduce(0) { $0 + $1.overallScore }
        return totalScore / Double(results.count)
    }

    var body: some View {
        HStack(spacing: 16) {
            // Latest Score
            VStack(spacing: 4) {
                Text("\(Int(latestResult?.overallScore ?? 0))%")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(colorForRiskLevel(latestResult?.riskLevel ?? .low))

                Text("Latest Score")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
            )

            // Average Score
            VStack(spacing: 4) {
                Text("\(Int(averageScore))%")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)

                Text("Average")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
            )

            // Total Tests
            VStack(spacing: 4) {
                Text("\(results.count)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.green)

                Text("Total Tests")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
            )
        }
    }

    private func colorForRiskLevel(_ riskLevel: RiskLevel) -> Color {
        switch riskLevel {
        case .low: return .green
        case .moderate: return .yellow
        case .high: return .orange
        case .severe: return .red
        }
    }
}

// MARK: - Result Card View
struct ResultCardView: View {
    let result: QuestionnaireResult

    var body: some View {
        HStack(spacing: 16) {
            // Risk Level Indicator
            VStack(spacing: 4) {
                Circle()
                    .fill(colorForRiskLevel(result.riskLevel))
                    .frame(width: 12, height: 12)

                Text("\(Int(result.overallScore))%")
                    .font(.caption)
                    .fontWeight(.semibold)
            }

            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(result.partner?.name ?? "Unknown Partner")
                        .font(.headline)

                    Spacer()

                    Text(result.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Text(result.riskLevel.rawValue)
                    .font(.subheadline)
                    .foregroundColor(colorForRiskLevel(result.riskLevel))

                if let firstFinding = result.keyFindings.first {
                    Text(firstFinding)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }

            // Arrow
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
        )
    }

    private func colorForRiskLevel(_ riskLevel: RiskLevel) -> Color {
        switch riskLevel {
        case .low: return .green
        case .moderate: return .yellow
        case .high: return .orange
        case .severe: return .red
        }
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.text.square")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            VStack(spacing: 8) {
                Text("No Assessments Yet")
                    .font(.headline)

                Text("Take your first relationship assessment to get started")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 40)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: User.self, inMemory: true)
        .environment(AppStateManager())
}