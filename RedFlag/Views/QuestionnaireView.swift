//
//  QuestionnaireView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct QuestionnaireView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppStateManager.self) private var appStateManager
    @State private var currentQuestionIndex = 0
    @State private var answers: [String: Int] = [:]
    @State private var selectedAnswerIndex: Int? = nil
    @State private var showingNameInput = false
    @State private var partnerName = ""
    @State private var showingResults = false

    let isFirstTime: Bool
    private let questions = QuestionnaireData.shared.questions

    var currentQuestion: Question {
        questions[currentQuestionIndex]
    }

    var progress: Double {
        Double(currentQuestionIndex + 1) / Double(questions.count)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress Bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Question \(currentQuestionIndex + 1) of \(questions.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(progress * 100))%")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    ProgressView(value: progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: .red))
                }
                .padding()

                ScrollView {
                    VStack(spacing: 24) {
                        // Question
                        VStack(spacing: 16) {
                            Text(currentQuestion.text)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)

                            Text(currentQuestion.category.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(8)
                        }
                        .padding(.top, 20)

                        // Answer Options
                        VStack(spacing: 12) {
                            ForEach(Array(currentQuestion.options.enumerated()), id: \.element.id) { index, option in
                                AnswerOptionButton(
                                    option: option,
                                    isSelected: selectedAnswerIndex == index,
                                    action: {
                                        selectedAnswerIndex = index
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // Navigation Buttons
                HStack(spacing: 16) {
                    if currentQuestionIndex > 0 {
                        Button("Previous") {
                            goToPreviousQuestion()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }

                    Spacer()

                    Button(currentQuestionIndex == questions.count - 1 ? "Finish" : "Continue") {
                        if currentQuestionIndex == questions.count - 1 {
                            finishQuestionnaire()
                        } else {
                            goToNextQuestion()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(selectedAnswerIndex == nil)
                }
                .padding()
            }
            .navigationTitle("Assessment")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showingNameInput) {
            PartnerNameInputView(partnerName: $partnerName, isFirstTime: isFirstTime) {
                showResults()
            }
        }
        .navigationDestination(isPresented: $showingResults) {
            ResultsView(answers: answers, partnerName: partnerName, isFirstTime: isFirstTime)
        }
        .onAppear {
            loadPreviousAnswer()
        }
    }

    private func loadPreviousAnswer() {
        selectedAnswerIndex = answers[currentQuestion.id]
    }

    private func goToNextQuestion() {
        guard let selectedIndex = selectedAnswerIndex else { return }

        answers[currentQuestion.id] = selectedIndex
        currentQuestionIndex += 1
        selectedAnswerIndex = answers[currentQuestion.id]
    }

    private func goToPreviousQuestion() {
        guard let selectedIndex = selectedAnswerIndex else { return }

        answers[currentQuestion.id] = selectedIndex
        currentQuestionIndex -= 1
        selectedAnswerIndex = answers[currentQuestion.id]
    }

    private func finishQuestionnaire() {
        guard let selectedIndex = selectedAnswerIndex else { return }

        answers[currentQuestion.id] = selectedIndex
        showingNameInput = true
    }

    private func showResults() {
        showingResults = true
    }
}

// MARK: - Answer Option Button
struct AnswerOptionButton: View {
    let option: AnswerOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(option.text)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.red)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.red : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Button Styles
//struct PrimaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.headline)
//            .foregroundColor(.white)
//            .padding()
//            .background(configuration.isPressed ? Color.red.opacity(0.8) : Color.red)
//            .cornerRadius(12)
//    }
//}
//
//struct SecondaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.headline)
//            .foregroundColor(.red)
//            .padding()
//            .background(
//                RoundedRectangle(cornerRadius: 12)
//                    .stroke(Color.red, lineWidth: 2)
//                    .background(configuration.isPressed ? Color.red.opacity(0.1) : Color.clear)
//            )
//            .cornerRadius(12)
//    }
//}
