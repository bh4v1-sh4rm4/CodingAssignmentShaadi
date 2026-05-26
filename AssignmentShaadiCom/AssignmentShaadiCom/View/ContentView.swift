//
//  ContentView.swift
//  AssignmentShaadiCom
//
//  Main screen — displays a scrollable list of match profile cards
//  with pull-to-refresh, offline banner, error banner, and empty state.
//

import SwiftUI
import CoreData

// MARK: - ContentView
struct ContentView: View {

    @ObservedObject var viewModel: MatchListViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                contentLayer
            }
            .navigationTitle("Matches")
            .task {
                await viewModel.loadProfiles()
            }
            .refreshable {
                await viewModel.loadProfiles()
            }
            .overlay(alignment: .bottom) {
                if let snackbar = viewModel.snackbar {
                    snackbarView(snackbar)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 24)
                }
            }
        }
    }

    // MARK: - Content Layer
    @ViewBuilder
    private var contentLayer: some View {
        if viewModel.isLoading && viewModel.profiles.isEmpty {
            VStack(spacing: 12) {
                ProgressView()
                    .controlSize(.large)
                Text("Finding matches...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        } else if viewModel.profiles.isEmpty {
            emptyStateView
        } else {
            profileListView
        }
    }

    // MARK: - Profile List View
    private var profileListView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if viewModel.isOffline {
                    offlineBanner
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                if let errorMessage = viewModel.errorMessage {
                    ErrorBannerView(message: errorMessage) {
                        withAnimation {
                            viewModel.errorMessage = nil
                        }
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.vertical, 4)
                }

                ForEach(viewModel.profiles, id: \.id) { profile in
                    MatchCardView(
                        profile: profile,
                        onAccept: { viewModel.acceptProfile(profile) },
                        onDecline: { viewModel.declineProfile(profile) }
                    )
                }
            }
            .padding(.vertical, 8)
            .animation(.easeInOut(duration: 0.3), value: viewModel.profiles.count)
        }
    }

    // MARK: - Offline Banner
    private var offlineBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "wifi.slash")
                .foregroundStyle(.blue)
            Text("You're offline. Showing cached data.")
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer()
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }

    // MARK: - Snackbar
    private func snackbarView(_ snackbar: MatchListViewModel.Snackbar) -> some View {
        let isAccepted = snackbar.status == .accepted
        return HStack(spacing: 10) {
            Image(systemName: isAccepted ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.title3)
                .foregroundStyle(.white)
            Text("\(snackbar.name) \(isAccepted ? "Accepted" : "Declined")")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(isAccepted ? Color.green : Color.red)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
    }

    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.2.slash")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("No Matches Found")
                .font(.title2)
                .fontWeight(.bold)
            Text("Pull down to refresh or check your internet connection.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// MARK: - Preview
#Preview {
    let context = PersistenceController.preview.container.viewContext
    let viewModel = MatchListViewModel(context: context)
    ContentView(viewModel: viewModel)
}
