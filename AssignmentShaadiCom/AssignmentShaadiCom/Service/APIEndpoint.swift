//
//  APIEndpoint.swift
//  AssignmentShaadiCom
//
//  Centralizes all API endpoint URLs in a type-safe enum.
//

import Foundation

// MARK: - APIEndpoint
enum APIEndpoint {
    case users

    var url: URL {
        switch self {
        case .users:
            return URL(string: "https://jsonplaceholder.typicode.com/users")!
        }
    }
}
