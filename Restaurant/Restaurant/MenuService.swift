//
//  MenuService.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//


import Foundation

enum NetworkError: LocalizedError {
    case badStatusCode(Int)

    var errorDescription: String? {
        switch self {
        case .badStatusCode(let code):
            switch code {
            case 400:
                return "The request was invalid."
            case 404:
                return "The requested page was not found."
            case 500...599:
                return "The restaurant server is having a problem."
            default:
                return "The server returned error \(code)."
            }
        }
    }
}

protocol MenuServiceProtocol: Sendable {
    func fetchCategories() async throws -> [String]
    func fetchMenuItems(category: String) async throws -> [MenuItem]
    func submitOrder(menuIDs: [Int]) async throws -> Int
}

struct MenuService: MenuServiceProtocol {
    private let baseURL = "http://localhost:8080"

    func fetch<T: Decodable>(
        _ type: T.Type,
        from url: URL
    ) async throws -> T {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        return try decoder.decode(type, from: data)
    }

    func fetchCategories() async throws -> [String] {
        guard let url = URL(string: "\(baseURL)/categories/") else {
            throw URLError(.badURL)
        }

        let response = try await fetch(
            CategoriesResponse.self,
            from: url
        )

        return response.categories
    }

    func fetchMenuItems(category: String) async throws -> [MenuItem] {
        guard var components = URLComponents(
            string: "\(baseURL)/menu/"
        ) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "category", value: category)
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let response = try await fetch(
            MenuResponse.self,
            from: url
        )

        return response.items
    }

    func submitOrder(menuIDs: [Int]) async throws -> Int {
        guard let url = URL(string: "\(baseURL)/order") else {
            throw URLError(.badURL)
        }

        let body = OrderRequest(menuIds: menuIDs)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        let result = try JSONDecoder().decode(
            OrderResponse.self,
            from: data
        )

        return result.preparationTime
    }
}
