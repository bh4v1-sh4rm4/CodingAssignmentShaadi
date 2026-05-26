//
//  ProfileAvatarView.swift
//  AssignmentShaadiCom
//
//  Full-width profile image placeholder using SF Symbol silhouettes
//  with deterministic gradient backgrounds based on userId.
//

import SwiftUI

// MARK: - ProfileAvatarView
struct ProfileAvatarView: View {

    let name: String
    let userId: Int64

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "person.fill")
                .resizable()
                .scaledToFit()
                .frame(height: 100)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.bottom, 12)
        }
        .frame(height: 160)
        .clipped()
    }

    private var gradientColors: [Color] {
        let palettes: [[Color]] = [
            [.blue, .purple],
            [.pink, .orange],
            [.teal, .cyan],
            [.indigo, .pink],
            [.orange, .red],
            [.green, .teal],
            [.purple, .indigo],
            [.red, .pink],
            [.cyan, .blue],
            [.mint, .green],
            [.brown, .orange]
        ]
        return palettes[Int(userId) % palettes.count]
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        ProfileAvatarView(name: "Leanne Graham", userId: 1)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        ProfileAvatarView(name: "Ervin Howell", userId: 2)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    .padding()
}
