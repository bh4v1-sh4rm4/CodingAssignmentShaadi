//
//  APIService.swift
//  AssignmentShaadiCom
//
//  Singleton network service using URLSession with async/await.
//  Accepts URLSession via init for dependency injection in tests.
//

import Foundation

// MARK: - APIService
final class APIService {

    static let shared = APIService()

    private let session: URLSession

    private init(session: URLSession = .shared) {
        self.session = session
    }

    /// Fetches user profiles from the JSONPlaceholder /users endpoint.
    func fetchUsers() async throws -> [UserDTO] {
        let (data, response) = try await session.data(from: APIEndpoint.users.url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode([UserDTO].self, from: data)
        } catch {
            throw APIError.decodingFailed(error)
        }
    }
}

// MARK: - APIError
enum APIError: LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpError(let statusCode):
            return "Server error (HTTP \(statusCode)). Please try again later."
        case .decodingFailed:
            return "Unable to process the server response."
        }
    }
}
