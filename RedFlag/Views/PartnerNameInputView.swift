//
//  PartnerNameInputView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct PartnerNameInputView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Binding var partnerName: String
    let isFirstTime: Bool
    let onComplete: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()

                // Icon
                Image(systemName: "person.2.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)

                // Title and Description
                VStack(spacing: 16) {
                    Text(isFirstTime ? "Tell us about your partner" : "Partner Information")
                        .font(.title)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text("This helps us personalize your results and track relationship patterns over time.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()

                // Partner Name Input
                VStack(spacing: 16) {
                    Text("What's your partner's name?")
                        .font(.headline)

                    TextField("Enter partner's name", text: $partnerName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal, 40)
                }

                // Continue Button
                Button(action: {
                    savePartnerAndContinue()
                }) {
                    Text("Continue to Results")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(partnerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.red)
                        .cornerRadius(12)
                        .padding(.horizontal, 40)
                }
                .disabled(partnerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Spacer()
            }
            .padding()
            .navigationTitle("Partner Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func savePartnerAndContinue() {
        let trimmedName = partnerName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        // Check if partner already exists
        let partnerDescriptor = FetchDescriptor<Partner>(
            predicate: #Predicate<Partner> { partner in
                partner.name == trimmedName
            }
        )

        do {
            let existingPartners = try modelContext.fetch(partnerDescriptor)
            if existingPartners.isEmpty {
                // Create new partner
                let newPartner = Partner(name: trimmedName)
                modelContext.insert(newPartner)
                try modelContext.save()
            }
        } catch {
            print("Failed to save partner: \(error)")
        }

        dismiss()
        onComplete()
    }
}

#Preview {
    PartnerNameInputView(partnerName: .constant(""), isFirstTime: true) {
        print("Complete")
    }
    .modelContainer(for: Partner.self, inMemory: true)
}