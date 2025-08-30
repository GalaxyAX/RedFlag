//
//  EventDetailView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI

struct EventDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let event: Event

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        Text(event.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        HStack {
                            Text(event.eventType.rawValue)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.gray.opacity(0.2))
                                )

                            Spacer()

                            HStack(spacing: 6) {
                                Circle()
                                    .fill(colorForSeverity(event.severity))
                                    .frame(width: 12, height: 12)

                                Text(event.severity.rawValue)
                                    .font(.subheadline)
                                    .foregroundColor(colorForSeverity(event.severity))
                                    .fontWeight(.semibold)
                            }
                        }
                    }

                    // Date
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Date")
                            .font(.headline)

                        Text(event.eventDate, style: .date)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }

                    // Description
                    if !event.eventDescription.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)

                            Text(event.eventDescription)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }

                    // Notes
                    if !event.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes")
                                .font(.headline)

                            Text(event.notes)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }

                    // Created date
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recorded")
                            .font(.headline)

                        Text(event.createdAt, style: .date)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Event Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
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
}

#Preview {
    EventDetailView(event: Event(
        title: "Sample Event",
        description: "This is a sample event description",
        eventType: .communication,
        eventDate: Date(),
        severity: .moderate,
        notes: "Some notes about this event"
    ))
}