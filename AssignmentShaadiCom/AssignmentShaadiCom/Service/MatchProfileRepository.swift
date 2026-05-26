//
//  MatchProfileRepository.swift
//  AssignmentShaadiCom
//
//  Repository pattern — single source of truth for all Core Data operations.
//  Abstracts Core Data from the ViewModel layer.
//
//  Sync strategy (upsert):
//  - Existing profiles: update all fields EXCEPT matchStatus (preserving accept/decline decisions)
//  - New profiles: insert with matchStatus = .pending
//

import CoreData

// MARK: - MatchProfileRepository
final class MatchProfileRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Fetch All Profiles
    func fetchAllProfiles() throws -> [MatchProfile] {
        let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MatchProfile.id, ascending: true)]
        return try context.fetch(request)
    }

    // MARK: - Sync Profiles from API
    /// Upserts API data into Core Data, preserving existing matchStatus values.
    func syncProfiles(from dtos: [UserDTO]) throws {
        // Index existing profiles by ID for O(1) lookup (avoids N+1 queries)
        let existingProfiles = try fetchAllProfiles()
        let profilesById = Dictionary(uniqueKeysWithValues: existingProfiles.map { ($0.id, $0) })

        for dto in dtos {
            let profileId = Int64(dto.id)

            if let existing = profilesById[profileId] {
                mapDTO(dto, to: existing)
            } else {
                let newProfile = MatchProfile(context: context)
                newProfile.id = profileId
                newProfile.matchStatus = MatchStatus.pending.rawValue
                mapDTO(dto, to: newProfile)
            }
        }

        try save()
    }

    // MARK: - Update Match Status
    /// Updates a profile's status (accept/decline). Works offline since it's Core Data only.
    func updateStatus(for profileId: Int64, to status: MatchStatus) throws {
        let request: NSFetchRequest<MatchProfile> = MatchProfile.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", profileId)
        request.fetchLimit = 1

        if let profile = try context.fetch(request).first {
            profile.matchStatus = status.rawValue
            try save()
        }
    }

    // MARK: - Private Helpers

    /// Maps DTO fields onto a MatchProfile, flattening nested address/company objects.
    /// matchStatus is intentionally NOT set here — it's managed separately.
    private func mapDTO(_ dto: UserDTO, to profile: MatchProfile) {
        profile.name = dto.name
        profile.username = dto.username
        profile.email = dto.email
        profile.phone = dto.phone
        profile.website = dto.website
        profile.street = dto.address.street
        profile.suite = dto.address.suite
        profile.city = dto.address.city
        profile.zipcode = dto.address.zipcode
        profile.latitude = dto.address.geo.lat
        profile.longitude = dto.address.geo.lng
        profile.companyName = dto.company.name
        profile.companyCatchPhrase = dto.company.catchPhrase
        profile.companyBs = dto.company.bs
    }

    private func save() throws {
        if context.hasChanges {
            try context.save()
        }
    }
}
