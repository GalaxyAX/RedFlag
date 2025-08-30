//
//  ArticleDetailView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct ArticleDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let article: Article

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        Text(article.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        HStack {
                            Text(article.category.rawValue)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.gray.opacity(0.2))
                                )

                            Spacer()

                            Text("\(article.readingTime) min read")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }

                    Divider()

                    // Content
                    Text(article.content)
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundColor(.primary)

                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("Article")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        toggleBookmark()
                    }) {
                        Image(systemName: article.isBookmarked ? "bookmark.fill" : "bookmark")
                            .foregroundColor(.red)
                    }
                }
            }
        }
    }

    private func toggleBookmark() {
        article.isBookmarked.toggle()

        do {
            try modelContext.save()
        } catch {
            print("Failed to update bookmark: \(error)")
        }
    }
}

#Preview {
    ArticleDetailView(article: Article(
        title: "Sample Article",
        content: "This is a sample article content that would be much longer in a real scenario.",
        category: .healthyRelationships,
        readingTime: 5
    ))
    .modelContainer(for: Article.self, inMemory: true)
}