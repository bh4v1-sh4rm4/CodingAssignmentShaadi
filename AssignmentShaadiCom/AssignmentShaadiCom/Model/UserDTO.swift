//
//  UserDTO.swift
//  AssignmentShaadiCom
//
//  Data Transfer Objects mapping to the JSONPlaceholder API response.
//  Used only for decoding — data is then mapped into Core Data's MatchProfile entity.
//

import Foundation

// MARK: - UserDTO
struct UserDTO: Codable, Identifiable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String
    let website: String
    let address: AddressDTO
    let company: CompanyDTO
}

// MARK: - AddressDTO
struct AddressDTO: Codable {
    let street: String
    let suite: String
    let city: String
    let zipcode: String
    let geo: GeoDTO
}

// MARK: - GeoDTO
struct GeoDTO: Codable {
    let lat: String
    let lng: String
}

// MARK: - CompanyDTO
struct CompanyDTO: Codable {
    let name: String
    let catchPhrase: String
    let bs: String
}
