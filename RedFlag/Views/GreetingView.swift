//
//  GreetingView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct GreetingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var userName: String = ""
    @State private var showingQuestionnaire = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()

                // App Icon/Logo
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.red)

                // Welcome Text
                VStack(spacing: 16) {
                    Text("Welcome to RedFlag")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text("Your relationship assessment companion")
                        .font(.title2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Description
                VStack(spacing: 12) {
                    Text("RedFlag helps you assess your relationship health through thoughtful questions and provides insights to help you make informed decisions.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Text("All your data stays private and secure on your device.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                // Name Input
                VStack(spacing: 16) {
                    Text("What's your name?")
                        .font(.headline)

                    TextField("Enter your name", text: $userName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal, 40)
                }

                // Continue Button
                Button(action: {
                    createUserAndProceed()
                }) {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.red)
                        .cornerRadius(12)
                        .padding(.horizontal, 40)
                }
                .disabled(userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Spacer()
            }
            .padding()
        }
        .navigationDestination(isPresented: $showingQuestionnaire) {
            QuestionnaireView(isFirstTime: true)
        }
    }

    private func createUserAndProceed() {
        let trimmedName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let newUser = User(name: trimmedName)
        modelContext.insert(newUser)

        do {
            try modelContext.save()
            showingQuestionnaire = true
        } catch {
            print("Failed to save user: \(error)")
        }
    }
}

#Preview {
    GreetingView()
        .modelContainer(for: User.self, inMemory: true)
}