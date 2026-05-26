//
//  ErrorBannerView.swift
//  AssignmentShaadiCom
//
//  Dismissible error banner shown at the top of the match list.
//  Non-blocking — cached profile data remains visible beneath it.
//

import SwiftUI

// MARK: - ErrorBannerView
struct ErrorBannerView: View {

    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .font(.body)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(2)

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
                    .font(.body)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal)
    }
}

// MARK: - Preview
#Preview {
    VStack {
        ErrorBannerView(message: "Server error (HTTP 500). Please try again later.") {}
        ErrorBannerView(message: "No internet connection. Connect to load profiles.") {}
    }
}
