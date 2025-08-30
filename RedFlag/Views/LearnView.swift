//
//  LearnView.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI
import SwiftData

struct LearnView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var articles: [Article]
    @State private var selectedCategory: ArticleCategory? = nil
    @State private var searchText = ""

    private var filteredArticles: [Article] {
        var filtered = articles

        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            filtered = filtered.filter { article in
                article.title.localizedCaseInsensitiveContains(searchText) ||
                article.content.localizedCaseInsensitiveContains(searchText)
            }
        }

        return filtered
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)

                    TextField("Search articles...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding()

                // Category Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterButton(
                            title: "All",
                            isSelected: selectedCategory == nil
                        ) {
                            selectedCategory = nil
                        }

                        ForEach(ArticleCategory.allCases, id: \.self) { category in
                            CategoryFilterButton(
                                title: category.rawValue,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)

                // Articles List
                if filteredArticles.isEmpty {
                    if articles.isEmpty {
                        EmptyLearnView()
                    } else {
                        NoResultsView()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredArticles) { article in
                                ArticleCardView(article: article)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Learn")
            .onAppear {
                loadSampleArticles()
            }
        }
    }

    private func loadSampleArticles() {
        // Only load sample articles if none exist
        if articles.isEmpty {
            let sampleArticles = createSampleArticles()
            for article in sampleArticles {
                modelContext.insert(article)
            }

            do {
                try modelContext.save()
            } catch {
                print("Failed to save sample articles: \(error)")
            }
        }
    }
}

// MARK: - Category Filter Button
struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .red)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.red : Color.clear)
                        .overlay(
                            Capsule()
                                .stroke(Color.red, lineWidth: 1)
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Article Card View
struct ArticleCardView: View {
    let article: Article
    @State private var showingDetail = false

    var body: some View {
        Button(action: {
            showingDetail = true
        }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(article.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)

                        Text(article.category.rawValue)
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
                        Text("\(article.readingTime) min read")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if article.isBookmarked {
                            Image(systemName: "bookmark.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }

                Text(article.content.prefix(150) + "...")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            ArticleDetailView(article: article)
        }
    }
}

// MARK: - Empty Learn View
struct EmptyLearnView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "book.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            VStack(spacing: 8) {
                Text("No Articles Available")
                    .font(.headline)

                Text("Educational content will appear here to help you learn about healthy relationships")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()
        }
    }
}

// MARK: - No Results View
struct NoResultsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.gray)

            Text("No articles found")
                .font(.headline)

            Text("Try adjusting your search or filter")
                .font(.body)
                .foregroundColor(.secondary)

            Spacer()
        }
    }
}

// MARK: - Sample Articles Data
func createSampleArticles() -> [Article] {
    return [
        Article(
            title: "Understanding Red Flags in Relationships",
            content: """
            Red flags are warning signs that indicate potential problems in a relationship. These behaviors often start small but can escalate over time. It's important to recognize these patterns early.

            Common red flags include:
            • Controlling behavior
            • Excessive jealousy
            • Isolation from friends and family
            • Verbal or emotional abuse
            • Disrespecting boundaries
            • Gaslighting or manipulation

            Trust your instincts. If something feels wrong, it probably is. Healthy relationships are built on mutual respect, trust, and communication.
            """,
            category: .redFlags,
            readingTime: 5
        ),
        Article(
            title: "Building Healthy Communication",
            content: """
            Effective communication is the foundation of any healthy relationship. It involves both speaking honestly and listening actively.

            Key principles of healthy communication:
            • Use "I" statements instead of "you" accusations
            • Listen to understand, not to respond
            • Stay calm during disagreements
            • Be specific about your needs
            • Show empathy and validation
            • Take breaks when emotions run high

            Remember, it's not about winning arguments—it's about understanding each other and finding solutions together.
            """,
            category: .communication,
            readingTime: 4
        ),
        Article(
            title: "Setting and Maintaining Boundaries",
            content: """
            Boundaries are essential for healthy relationships. They define what you're comfortable with and how you want to be treated.

            Types of boundaries:
            • Physical boundaries (personal space, touch)
            • Emotional boundaries (sharing feelings, privacy)
            • Time boundaries (personal time, commitments)
            • Digital boundaries (social media, phone use)

            Setting boundaries:
            1. Identify your limits
            2. Communicate them clearly
            3. Be consistent in enforcing them
            4. Don't feel guilty for having boundaries

            A partner who respects your boundaries shows they respect you.
            """,
            category: .boundaries,
            readingTime: 6
        )
    ]
}

#Preview {
    LearnView()
        .modelContainer(for: Article.self, inMemory: true)
}