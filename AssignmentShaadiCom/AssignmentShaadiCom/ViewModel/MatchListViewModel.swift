//
//  MatchListViewModel.swift
//  AssignmentShaadiCom
//
//  MVVM ViewModel — bridges the data layer (Repository + APIService)
//  and the presentation layer (SwiftUI Views).
//
//  Implements an offline-first strategy:
//  1. Load cached profiles from Core Data (instant display)
//  2. Fetch fresh data from API if online
//  3. Auto-sync when device reconnects
//

import Foundation
import CoreData
import SwiftUI
import Combine

// MARK: - MatchListViewModel
@MainActor
final class MatchListViewModel: ObservableObject {

    // MARK: - Snackbar
    struct Snackbar: Equatable {
        let name: String
        let status: MatchStatus
    }

    // MARK: - Published Properties
    @Published private(set) var profiles: [MatchProfile] = []
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published private(set) var isOffline: Bool = false
    @Published private(set) var snackbar: Snackbar?

    // MARK: - Dependencies
    private let repository: MatchProfileRepository
    private let apiService: APIService
    private let networkMonitor: NetworkMonitor
    private var connectivityTask: Task<Void, Never>?
    private var snackbarTask: Task<Void, Never>?

    init(
        context: NSManagedObjectContext,
        apiService: APIService = .shared,
        networkMonitor: NetworkMonitor = .shared
    ) {
        self.repository = MatchProfileRepository(context: context)
        self.apiService = apiService
        self.networkMonitor = networkMonitor
        startObservingConnectivity()
    }

    deinit {
        connectivityTask?.cancel()
        snackbarTask?.cancel()
    }

    // MARK: - Public Methods

    /// Loads from Core Data first, then refreshes from API if online.
    func loadProfiles() async {
        isLoading = true
        errorMessage = nil

        loadFromCoreData()

        if networkMonitor.isConnected {
            isOffline = false
            do {
                let users = try await apiService.fetchUsers()
                try repository.syncProfiles(from: users)
                loadFromCoreData()
            } catch {
                errorMessage = error.localizedDescription
            }
        } else {
            isOffline = true
        }

        isLoading = false
    }

    func acceptProfile(_ profile: MatchProfile) {
        withAnimation(.easeInOut(duration: 0.3)) {
            updateProfileStatus(profile, to: .accepted)
        }
        showSnackbar(name: profile.name ?? "User", status: .accepted)
    }

    func declineProfile(_ profile: MatchProfile) {
        withAnimation(.easeInOut(duration: 0.3)) {
            updateProfileStatus(profile, to: .declined)
        }
        showSnackbar(name: profile.name ?? "User", status: .declined)
    }

    private func showSnackbar(name: String, status: MatchStatus) {
        snackbarTask?.cancel()
        withAnimation(.spring(duration: 0.35)) {
            snackbar = Snackbar(name: name, status: status)
        }
        snackbarTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) {
                snackbar = nil
            }
        }
    }

    // MARK: - Private Methods

    private func loadFromCoreData() {
        do {
            profiles = try repository.fetchAllProfiles()
        } catch {
            errorMessage = "Unable to load cached profiles."
        }
    }

    private func updateProfileStatus(_ profile: MatchProfile, to status: MatchStatus) {
        do {
            try repository.updateStatus(for: profile.id, to: status)
            // Manual notify needed — Core Data objects are reference types,
            // so mutating a property doesn't trigger @Published on the array
            objectWillChange.send()
        } catch {
            errorMessage = "Unable to save your choice. Please try again."
        }
    }

    /// Observes connectivity via AsyncStream; auto-syncs on reconnect.
    private func startObservingConnectivity() {
        connectivityTask = Task { [weak self] in
            guard let self = self else { return }
            for await isConnected in self.networkMonitor.connectivityStream {
                self.isOffline = !isConnected
                if isConnected {
                    await self.loadProfiles()
                }
            }
        }
    }
}
