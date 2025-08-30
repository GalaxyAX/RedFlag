//
//  CustomCards.swift
//  RedFlag
//
//  Created by Andrii Zlenko on 8/29/25.
//

import SwiftUI

// MARK: - Base Card View
struct BaseCard<Content: View>: View {
    let content: Content
    let backgroundColor: Color
    let borderColor: Color
    let cornerRadius: CGFloat
    let padding: CGFloat

    init(
        backgroundColor: Color = Color.gray.opacity(0.05),
        borderColor: Color = Color.gray.opacity(0.2),
        cornerRadius: CGFloat = 12,
        padding: CGFloat = 16,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.cornerRadius = cornerRadius
        self.padding = padding
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(borderColor, lineWidth: 1)
                    )
            )
    }
}

// MARK: - Info Card
struct InfoCard: View {
    let title: String
    let subtitle: String?
    let icon: String
    let iconColor: Color
    let action: (() -> Void)?

    init(title: String, subtitle: String? = nil, icon: String, iconColor: Color = .blue, action: (() -> Void)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.iconColor = iconColor
        self.action = action
    }

    var body: some View {
        BaseCard {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(iconColor)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                if action != nil {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .onTapGesture {
            action?()
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let trend: StatTrend?

    enum StatTrend {
        case up, down, neutral

        var icon: String {
            switch self {
            case .up: return "arrow.up"
            case .down: return "arrow.down"
            case .neutral: return "minus"
            }
        }

        var color: Color {
            switch self {
            case .up: return .green
            case .down: return .red
            case .neutral: return .gray
            }
        }
    }

    init(title: String, value: String, icon: String, color: Color, trend: StatTrend? = nil) {
        self.title = title
        self.value = value
        self.icon = icon
        self.color = color
        self.trend = trend
    }

    var body: some View {
        BaseCard {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)

                    Spacer()

                    if let trend = trend {
                        Image(systemName: trend.icon)
                            .font(.caption)
                            .foregroundColor(trend.color)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(value)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(color)

                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// MARK: - Alert Card
struct AlertCard: View {
    let title: String
    let message: String
    let alertType: AlertType
    let action: (() -> Void)?

    enum AlertType {
        case info, warning, error, success

        var color: Color {
            switch self {
            case .info: return .blue
            case .warning: return .orange
            case .error: return .red
            case .success: return .green
            }
        }

        var icon: String {
            switch self {
            case .info: return "info.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .error: return "xmark.circle.fill"
            case .success: return "checkmark.circle.fill"
            }
        }
    }

    init(title: String, message: String, alertType: AlertType, action: (() -> Void)? = nil) {
        self.title = title
        self.message = message
        self.alertType = alertType
        self.action = action
    }

    var body: some View {
        BaseCard(
            backgroundColor: alertType.color.opacity(0.1),
            borderColor: alertType.color.opacity(0.3)
        ) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: alertType.icon)
                    .font(.title3)
                    .foregroundColor(alertType.color)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(message)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()
            }
        }
        .onTapGesture {
            action?()
        }
    }
}