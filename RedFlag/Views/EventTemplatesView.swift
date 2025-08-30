//
//  EventTemplatesView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI

struct EventTemplate {
    let title: String
    let description: String
    let eventType: EventType
    let severity: EventSeverity
}

struct EventTemplatesView: View {
    @Environment(\.dismiss) private var dismiss
    let onTemplateSelected: (EventTemplate) -> Void

    private let templates: [EventTemplate] = [
        EventTemplate(
            title: "Ignored my boundaries",
            description: "Partner continued behavior after I clearly expressed my boundaries",
            eventType: .respect,
            severity: .moderate
        ),
        EventTemplate(
            title: "Silent treatment",
            description: "Partner stopped communicating without explanation",
            eventType: .communication,
            severity: .moderate
        ),
        EventTemplate(
            title: "Controlling behavior",
            description: "Partner tried to control my actions, decisions, or relationships",
            eventType: .respect,
            severity: .major
        ),
        EventTemplate(
            title: "Jealousy incident",
            description: "Partner showed excessive jealousy over normal interactions",
            eventType: .trust,
            severity: .moderate
        ),
        EventTemplate(
            title: "Emotional manipulation",
            description: "Partner used guilt, shame, or emotional pressure to influence me",
            eventType: .emotional,
            severity: .major
        ),
        EventTemplate(
            title: "Broke promise/commitment",
            description: "Partner failed to follow through on an important commitment",
            eventType: .trust,
            severity: .moderate
        ),
        EventTemplate(
            title: "Public embarrassment",
            description: "Partner embarrassed or belittled me in front of others",
            eventType: .respect,
            severity: .major
        ),
        EventTemplate(
            title: "Financial control",
            description: "Partner restricted or controlled my access to money or financial decisions",
            eventType: .financial,
            severity: .major
        ),
        EventTemplate(
            title: "Isolated from friends/family",
            description: "Partner discouraged or prevented me from seeing loved ones",
            eventType: .social,
            severity: .severe
        ),
        EventTemplate(
            title: "Verbal aggression",
            description: "Partner raised voice, yelled, or used harsh language",
            eventType: .emotional,
            severity: .major
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Select a template to quickly add common relationship events. You can customize the details after selection.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                ForEach(templates, id: \.title) { template in
                    Button(action: {
                        onTemplateSelected(template)
                        dismiss()
                    }) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(template.title)
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                Spacer()

                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(colorForSeverity(template.severity))
                                        .frame(width: 8, height: 8)

                                    Text(template.severity.rawValue)
                                        .font(.caption)
                                        .foregroundColor(colorForSeverity(template.severity))
                                }
                            }

                            Text(template.description)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.leading)

                            Text(template.eventType.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(
                                    Capsule()
                                        .fill(Color.gray.opacity(0.2))
                                )
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("Event Templates")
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
    EventTemplatesView { _ in }
}