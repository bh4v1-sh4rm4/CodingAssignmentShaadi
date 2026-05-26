//
//  MatchCardView.swift
//  AssignmentShaadiCom
//
//  Card displaying a match profile with a large profile image,
//  contact info, and Accept/Decline buttons (or status badge).
//

import SwiftUI
import CoreData

// MARK: - MatchCardView
struct MatchCardView: View {

    let profile: MatchProfile
    let onAccept: () -> Void
    let onDecline: () -> Void

    private var status: MatchStatus {
        MatchStatus(rawValue: profile.matchStatus) ?? .pending
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Profile image — covers ~40% of total card height
            ProfileAvatarView(name: profile.name ?? "", userId: profile.id)

            headerSection
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

            Divider()
                .padding(.horizontal, 16)

            contactSection
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

            Divider()
                .padding(.horizontal, 16)

            actionSection
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }

    // MARK: - Header Section
    @ViewBuilder
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(profile.name ?? "Unknown")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .lineLimit(1)

            if let company = profile.companyName, !company.isEmpty {
                Text(company)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            if let city = profile.city, !city.isEmpty {
                Label(city, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    // MARK: - Contact Section
    @ViewBuilder
    private var contactSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let email = profile.email, !email.isEmpty {
                Label(email, systemImage: "envelope")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            if let phone = profile.phone, !phone.isEmpty {
                Label(phone, systemImage: "phone")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            if let website = profile.website, !website.isEmpty {
                Label(website, systemImage: "globe")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    // MARK: - Action Section
    @ViewBuilder
    private var actionSection: some View {
        if status == .pending {
            HStack(spacing: 12) {
                Button(action: onDecline) {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark")
                        Text("Decline")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .controlSize(.large)

                Button(action: onAccept) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark")
                        Text("Accept")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .controlSize(.large)
            }
        } else {
            HStack {
                Spacer()
                StatusBadgeView(status: status)
                Spacer()
            }
        }
    }
}

// MARK: - Preview
#Preview {
    let context = PersistenceController.preview.container.viewContext
    let profile = MatchProfile(context: context)
    profile.id = 1
    profile.name = "Leanne Graham"
    profile.email = "leanne@example.com"
    profile.phone = "1-770-736-8031"
    profile.city = "Gwenborough"
    profile.companyName = "Romaguera-Crona"
    profile.website = "hildegard.org"
    profile.matchStatus = 0

    return VStack {
        MatchCardView(profile: profile, onAccept: {}, onDecline: {})
    }
    .background(Color(.systemGroupedBackground))
}
