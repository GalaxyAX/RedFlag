//
//  AppStateManager.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

@Observable
class AppStateManager {
    // MARK: - App State Properties
    var isFirstLaunch: Bool = true
    var hasCompletedFirstQuestionnaire: Bool = false
    var currentUser: User?
    var isLoading: Bool = false
    var errorMessage: String?

    // MARK: - Navigation State
    var selectedTab: Int = 0
    var showingQuestionnaire: Bool = false
    var showingResults: Bool = false

    // MARK: - Data State
    var lastSyncDate: Date?
    var totalAssessments: Int = 0
    var totalEvents: Int = 0
    var totalPartners: Int = 0

    // MARK: - App Lifecycle Methods
    func checkAppState(modelContext: ModelContext) {
        isLoading = true
        errorMessage = nil

        do {
            // Check if user exists
            let userDescriptor = FetchDescriptor<User>()
            let users = try modelContext.fetch(userDescriptor)

            if let user = users.first {
                currentUser = user
                isFirstLaunch = false
                hasCompletedFirstQuestionnaire = user.hasCompletedOnboarding

                // Update data counts
                updateDataCounts(modelContext: modelContext)
            } else {
                isFirstLaunch = true
                hasCompletedFirstQuestionnaire = false
                resetDataCounts()
            }

            lastSyncDate = Date()
        } catch {
            print("Failed to fetch users: \(error)")
            errorMessage = "Failed to load app data"
            isFirstLaunch = true
            hasCompletedFirstQuestionnaire = false
            resetDataCounts()
        }

        isLoading = false
    }

    func completeOnboarding(modelContext: ModelContext) {
        guard let user = currentUser else { return }

        user.hasCompletedOnboarding = true
        hasCompletedFirstQuestionnaire = true

        do {
            try modelContext.save()
            updateDataCounts(modelContext: modelContext)
        } catch {
            print("Failed to save onboarding completion: \(error)")
            errorMessage = "Failed to complete onboarding"
        }
    }

    // MARK: - User Management
    func createUser(name: String, modelContext: ModelContext) -> Bool {
        let newUser = User(name: name)
        modelContext.insert(newUser)

        do {
            try modelContext.save()
            currentUser = newUser
            return true
        } catch {
            print("Failed to create user: \(error)")
            errorMessage = "Failed to create user profile"
            return false
        }
    }

    func updateUser(name: String, modelContext: ModelContext) -> Bool {
        guard let user = currentUser else { return false }

        user.name = name

        do {
            try modelContext.save()
            return true
        } catch {
            print("Failed to update user: \(error)")
            errorMessage = "Failed to update profile"
            return false
        }
    }

    // MARK: - Data Management
    private func updateDataCounts(modelContext: ModelContext) {
        do {
            // Count assessments
            let assessmentDescriptor = FetchDescriptor<QuestionnaireResult>()
            totalAssessments = try modelContext.fetchCount(assessmentDescriptor)

            // Count events
            let eventDescriptor = FetchDescriptor<Event>()
            totalEvents = try modelContext.fetchCount(eventDescriptor)

            // Count partners
            let partnerDescriptor = FetchDescriptor<Partner>()
            totalPartners = try modelContext.fetchCount(partnerDescriptor)

        } catch {
            print("Failed to update data counts: \(error)")
            resetDataCounts()
        }
    }

    private func resetDataCounts() {
        totalAssessments = 0
        totalEvents = 0
        totalPartners = 0
    }

    func refreshData(modelContext: ModelContext) {
        updateDataCounts(modelContext: modelContext)
        lastSyncDate = Date()
    }

    // MARK: - Navigation Management
    func navigateToTab(_ tab: Int) {
        selectedTab = tab
    }

    func startQuestionnaire() {
        showingQuestionnaire = true
    }

    func completeQuestionnaire() {
        showingQuestionnaire = false
        showingResults = true
    }

    func dismissResults() {
        showingResults = false
    }

    // MARK: - Error Handling
    func clearError() {
        errorMessage = nil
    }

    func setError(_ message: String) {
        errorMessage = message
    }

    // MARK: - Data Export/Import
    func exportUserData(modelContext: ModelContext) -> [String: Any]? {
        guard let user = currentUser else { return nil }

        do {
            // Fetch all user data - fetch all and filter in memory for simplicity
            let assessmentDescriptor = FetchDescriptor<QuestionnaireResult>()
            let allAssessments = try modelContext.fetch(assessmentDescriptor)
            let assessments = allAssessments.filter { $0.user?.id == user.id }

            let eventDescriptor = FetchDescriptor<Event>()
            let allEvents = try modelContext.fetch(eventDescriptor)
            let events = allEvents.filter { $0.user?.id == user.id }

            // Create export data structure
            let exportData: [String: Any] = [
                "user": [
                    "name": user.name,
                    "createdAt": user.createdAt,
                    "hasCompletedOnboarding": user.hasCompletedOnboarding
                ],
                "assessments": assessments.map { assessment in
                    [
                        "id": assessment.id.uuidString,
                        "createdAt": assessment.createdAt,
                        "answers": assessment.answers,
                        "overallScore": assessment.overallScore,
                        "riskLevel": assessment.riskLevel.rawValue,
                        "keyFindings": assessment.keyFindings,
                        "recommendations": assessment.recommendations,
                        "partnerName": assessment.partner?.name ?? ""
                    ]
                },
                "events": events.map { event in
                    [
                        "id": event.id.uuidString,
                        "title": event.title,
                        "description": event.eventDescription,
                        "eventType": event.eventType.rawValue,
                        "severity": event.severity.rawValue,
                        "eventDate": event.eventDate,
                        "createdAt": event.createdAt,
                        "notes": event.notes
                    ]
                },
                "exportDate": Date(),
                "appVersion": "1.0.0"
            ]

            return exportData

        } catch {
            print("Failed to export user data: \(error)")
            setError("Failed to export data")
            return nil
        }
    }

    // MARK: - App Statistics
    func getAppStatistics(modelContext: ModelContext) -> AppStatistics? {
        guard let user = currentUser else { return nil }

        do {
            let assessmentDescriptor = FetchDescriptor<QuestionnaireResult>(
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            let allAssessments = try modelContext.fetch(assessmentDescriptor)
            let assessments = allAssessments.filter { $0.user?.id == user.id }

            let eventDescriptor = FetchDescriptor<Event>(
                sortBy: [SortDescriptor(\.eventDate, order: .reverse)]
            )
            let allEvents = try modelContext.fetch(eventDescriptor)
            let events = allEvents.filter { $0.user?.id == user.id }

            return AppStatistics(
                totalAssessments: assessments.count,
                totalEvents: events.count,
                totalPartners: totalPartners,
                latestAssessment: assessments.first,
                latestEvent: events.first,
                memberSince: user.createdAt
            )

        } catch {
            print("Failed to get app statistics: \(error)")
            return nil
        }
    }
}

// MARK: - App Statistics Model
struct AppStatistics {
    let totalAssessments: Int
    let totalEvents: Int
    let totalPartners: Int
    let latestAssessment: QuestionnaireResult?
    let latestEvent: Event?
    let memberSince: Date
}