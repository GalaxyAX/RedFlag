//
//  Article.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import Foundation
import SwiftData

@Model
final class Article {
    var id: UUID
    var title: String
    var content: String
    var category: ArticleCategory
    var createdAt: Date
    var readingTime: Int // in minutes
    var isBookmarked: Bool

    init(title: String, content: String, category: ArticleCategory, readingTime: Int) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.category = category
        self.createdAt = Date()
        self.readingTime = readingTime
        self.isBookmarked = false
    }
}

enum ArticleCategory: String, CaseIterable, Codable {
    case healthyRelationships = "Healthy Relationships"
    case redFlags = "Red Flags"
    case communication = "Communication"
    case boundaries = "Boundaries"
    case selfCare = "Self Care"
    case recovery = "Recovery"
    case resources = "Resources"
}