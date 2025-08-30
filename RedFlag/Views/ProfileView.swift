//
//  ProfileView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager
    @Query private var questionnaireResults: [QuestionnaireResult]
    @Query private var events: [Event]
    @Query private var partners: [Partner]

    @State private var showingEditProfile = false
    @State private var showingDataExport = false

    var body: some View {
        NavigationStack {
            List {
                // Profile Header
                Section {
                    HStack(spacing: 16) {
                        // Profile Image Placeholder
                        Circle()
                            .fill(Color.red.opacity(0.2))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(appStateManager.currentUser?.name.prefix(1).uppercased() ?? "U")
                                    .font(.title)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.red)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(appStateManager.currentUser?.name ?? "User")
                                .font(.title2)
                                .fontWeight(.semibold)

                            Text("Member since \(appStateManager.currentUser?.createdAt.formatted(date: .abbreviated, time: .omitted) ?? "")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Button("Edit") {
                            showingEditProfile = true
                        }
                        .font(.subheadline)
                        .foregroundColor(.red)
                    }
                    .padding(.vertical, 8)
                }

                // Statistics
                Section("Your Activity") {
                    StatisticRow(
                        icon: "chart.bar.fill",
                        title: "Assessments Completed",
                        value: "\(questionnaireResults.count)",
                        color: .blue
                    )

                    StatisticRow(
                        icon: "calendar.badge.plus",
                        title: "Events Recorded",
                        value: "\(events.count)",
                        color: .orange
                    )

                    StatisticRow(
                        icon: "person.2.fill",
                        title: "Partners Tracked",
                        value: "\(partners.count)",
                        color: .green
                    )
                }

                // Data Management
                Section("Data Management") {
                    NavigationLink(destination: DataOverviewView()) {
                        Label("View All Data", systemImage: "folder.fill")
                    }

                    Button(action: {
                        showingDataExport = true
                    }) {
                        Label("Export Data", systemImage: "square.and.arrow.up")
                            .foregroundColor(.primary)
                    }

                    Button(action: {
                        // Clear all data with confirmation
                    }) {
                        Label("Clear All Data", systemImage: "trash")
                            .foregroundColor(.red)
                    }
                }

                // Support & Resources
                Section("Support & Resources") {
                    Link(destination: URL(string: "https://www.thehotline.org")!) {
                        Label("National Domestic Violence Hotline", systemImage: "phone.fill")
                    }

                    Link(destination: URL(string: "https://www.loveisrespect.org")!) {
                        Label("Love is Respect", systemImage: "heart.fill")
                    }

                    NavigationLink(destination: EmptyView()) {
                        Label("Crisis Resources", systemImage: "exclamationmark.triangle.fill")
                    }
                }

                // App Information
                Section("About") {
                    HStack {
                        Text("App Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    NavigationLink(destination: EmptyView()) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }

                    NavigationLink(destination: EmptyView()) {
                        Label("Terms of Service", systemImage: "doc.text.fill")
                    }
                }
            }
            .navigationTitle("Profile")
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileView()
        }
        .sheet(isPresented: $showingDataExport) {
            DataExportView()
        }
    }
}

// MARK: - Statistic Row
struct StatisticRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 20)

            Text(title)
                .font(.body)

            Spacer()

            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager

    @State private var name: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Information") {
                    TextField("Name", text: $name)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            name = appStateManager.currentUser?.name ?? ""
        }
    }

    private func saveProfile() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        appStateManager.currentUser?.name = trimmedName

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save profile: \(error)")
        }
    }
}

// MARK: - Data Overview View
struct DataOverviewView: View {
    @Query private var questionnaireResults: [QuestionnaireResult]
    @Query private var events: [Event]
    @Query private var partners: [Partner]

    var body: some View {
        List {
            Section("Assessment Results") {
                Text("\(questionnaireResults.count) total assessments")
                if let latest = questionnaireResults.first {
                    Text("Latest: \(latest.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .foregroundColor(.secondary)
                }
            }

            Section("Events") {
                Text("\(events.count) total events recorded")
                if let latest = events.first {
                    Text("Latest: \(latest.eventDate.formatted(date: .abbreviated, time: .omitted))")
                        .foregroundColor(.secondary)
                }
            }

            Section("Partners") {
                ForEach(partners) { partner in
                    Text(partner.name)
                }
            }
        }
        .navigationTitle("Data Overview")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Data Export View
struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)

                VStack(spacing: 8) {
                    Text("Export Your Data")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Export all your assessment results, events, and personal data in a secure format")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button("Export Data") {
                    // Implement data export functionality
                    dismiss()
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: User.self, inMemory: true)
        .environment(AppStateManager())
}