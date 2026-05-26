//
//  StatusBadgeView.swift
//  AssignmentShaadiCom
//
//  Colored capsule badge showing the match decision status.
//  Replaces the action buttons after accept/decline.
//

import SwiftUI

// MARK: - StatusBadgeView
struct StatusBadgeView: View {

    let status: MatchStatus

    var body: some View {
        Label(status.displayText, systemImage: status.iconName)
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(status.foregroundColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(status.backgroundColor)
            .clipShape(Capsule())
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        StatusBadgeView(status: .accepted)
        StatusBadgeView(status: .declined)
        StatusBadgeView(status: .pending)
    }
    .padding()
}
