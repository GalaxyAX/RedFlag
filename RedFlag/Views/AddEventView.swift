//
//  AddEventView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct AddEventView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager

    @State private var title = ""
    @State private var description = ""
    @State private var selectedEventType: EventType = .communication
    @State private var selectedSeverity: EventSeverity = .minor
    @State private var eventDate = Date()
    @State private var notes = ""
    @State private var showingEventTemplates = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Event Details") {
                    TextField("Event Title", text: $title)

                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)

                    DatePicker("Date", selection: $eventDate, displayedComponents: .date)
                }

                Section("Category") {
                    Picker("Event Type", selection: $selectedEventType) {
                        ForEach(EventType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }

                Section("Severity") {
                    Picker("Severity Level", selection: $selectedSeverity) {
                        ForEach(EventSeverity.allCases, id: \.self) { severity in
                            HStack {
                                Circle()
                                    .fill(colorForSeverity(severity))
                                    .frame(width: 12, height: 12)
                                Text(severity.rawValue)
                            }
                            .tag(severity)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Section("Additional Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section {
                    Button("Use Event Template") {
                        showingEventTemplates = true
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Add Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEvent()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .sheet(isPresented: $showingEventTemplates) {
            EventTemplatesView { template in
                applyTemplate(template)
            }
        }
    }

    private func colorForSeverity(_ severity: EventSeverity) -> Color {
        switch severity {
        case .minor: return .green
        case .moderate: return .yellow
        case .major: return .orange
        case .severe: return .red
        }
    }

    private func saveEvent() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        let newEvent = Event(
            title: trimmedTitle,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            eventType: selectedEventType,
            eventDate: eventDate,
            severity: selectedSeverity,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        newEvent.user = appStateManager.currentUser
        modelContext.insert(newEvent)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save event: \(error)")
        }
    }

    private func applyTemplate(_ template: EventTemplate) {
        title = template.title
        description = template.description
        selectedEventType = template.eventType
        selectedSeverity = template.severity
    }
}