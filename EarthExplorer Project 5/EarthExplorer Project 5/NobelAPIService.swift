//
//  NobelAPIService.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/17/26.
//


import Foundation

// MARK: - Nobel Winner Model

struct NobelWinner: Codable, Identifiable {
    let id: String
    let name: String
    let category: String
    let motivation: String
}

// MARK: - API Response Models

private struct NobelResponse: Decodable {
    let nobelPrizes: [NobelPrize]
}

private struct NobelPrize: Decodable {
    let awardYear: String
    let category: EnglishText
    let laureates: [NobelLaureate]?
}

private struct EnglishText: Decodable {
    let en: String?
}

private struct NobelLaureate: Decodable {
    let id: String?
    let knownName: EnglishText?
    let fullName: EnglishText?
    let orgName: EnglishText?
    let motivation: EnglishText?
}

// MARK: - Errors

enum NobelAPIError: LocalizedError {
    case invalidURL
    case badResponse
    case badStatusCode(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Could not create the Nobel Prize URL."

        case .badResponse:
            return "Could not load Nobel Prize winners."

        case .badStatusCode(let code):
            return "The server returned error \(code)."
        }
    }
}

// MARK: - Nobel API Service

struct NobelAPIService {

    func fetchWinners(for year: Int) async throws -> [NobelWinner] {

        var components = URLComponents(
            string: "https://api.nobelprize.org/2.1/nobelPrizes"
        )

        components?.queryItems = [
            URLQueryItem(
                name: "nobelPrizeYear",
                value: String(year)
            ),
            URLQueryItem(
                name: "limit",
                value: "100"
            )
        ]

        guard let url = components?.url else {
            throw NobelAPIError.invalidURL
        }

        print("Downloading Nobel winners for \(year)")

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NobelAPIError.badResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NobelAPIError.badStatusCode(
                httpResponse.statusCode
            )
        }

        let decoded = try JSONDecoder().decode(
            NobelResponse.self,
            from: data
        )

        let prizes = decoded.nobelPrizes.filter {
            $0.awardYear == String(year)
        }

        let winners = prizes.flatMap { prize in
            (prize.laureates ?? []).map { laureate in

                let name = laureate.knownName?.en
                    ?? laureate.fullName?.en
                    ?? laureate.orgName?.en
                    ?? "Unknown Winner"

                let category = prize.category.en
                    ?? "Nobel Prize"

                let motivation = laureate.motivation?.en
                    ?? "No description available."

                return NobelWinner(
                    id: "\(year)-\(category)-\(laureate.id ?? name)",
                    name: name,
                    category: category,
                    motivation: motivation
                )
            }
        }

        return winners
    }
}
