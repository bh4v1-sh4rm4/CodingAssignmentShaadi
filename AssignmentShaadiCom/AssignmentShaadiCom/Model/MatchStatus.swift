//
//  MatchStatus.swift
//  AssignmentShaadiCom
//
//  Type-safe enum mapping to Core Data's Int16 matchStatus attribute.
//

import SwiftUI

// MARK: - MatchStatus
enum MatchStatus: Int16, CaseIterable {
    case pending  = 0
    case accepted = 1
    case declined = 2

    var displayText: String {
        switch self {
        case .pending:  return "Pending"
        case .accepted: return "Member Accepted"
        case .declined: return "Member Declined"
        }
    }

    var iconName: String {
        switch self {
        case .pending:  return "questionmark.circle"
        case .accepted: return "checkmark.circle.fill"
        case .declined: return "xmark.circle.fill"
        }
    }

    var foregroundColor: Color {
        switch self {
        case .pending:  return .secondary
        case .accepted: return .green
        case .declined: return .red
        }
    }

    var backgroundColor: Color {
        switch self {
        case .pending:  return Color.secondary.opacity(0.12)
        case .accepted: return Color.green.opacity(0.12)
        case .declined: return Color.red.opacity(0.12)
        }
    }
}
