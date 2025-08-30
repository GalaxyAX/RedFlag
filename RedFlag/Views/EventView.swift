//
//  EventView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct EventView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager
    @Query(sort: \Event.eventDate, order: .reverse) private var events: [Event]
    @State private var showingAddEvent = false
    @State private var selectedEventType: EventType? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if events.isEmpty {
                    EmptyEventsView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(events) { event in
                                EventCardView(event: event)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Events")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddEvent = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddEvent) {
            AddEventView()
        }
    }
}

// MARK: - Event Card View
struct EventCardView: View {
    let event: Event
    @State private var showingDetails = false

    var body: some View {
        Button(action: {
            showingDetails = true
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)

                        Text(event.eventType.rawValue)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.gray.opacity(0.2))
                            )
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text(event.eventDate, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        // Severity indicator
                        HStack(spacing: 4) {
                            Circle()
                                .fill(colorForSeverity(event.severity))
                                .frame(width: 8, height: 8)

                            Text(event.severity.rawValue)
                                .font(.caption)
                                .foregroundColor(colorForSeverity(event.severity))
                        }
                    }
                }

                // Description
                if !event.eventDescription.isEmpty {
                    Text(event.eventDescription)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                }

                // Notes preview
                if !event.notes.isEmpty {
                    Text("Notes: \(event.notes)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(colorForSeverity(event.severity).opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetails) {
            EventDetailView(event: event)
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

// MARK: - Empty Events View
struct EmptyEventsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            VStack(spacing: 8) {
                Text("No Events Recorded")
                    .font(.headline)

                Text("Track important relationship events to identify patterns and trends over time")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()
        }
    }
}