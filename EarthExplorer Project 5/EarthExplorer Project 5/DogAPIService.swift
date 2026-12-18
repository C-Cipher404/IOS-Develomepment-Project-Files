//
//  DogAPIService.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/15/26.
//


import Foundation
import UIKit

struct DogPicture {
    let imageData: Data
    let sourceURL: String
}

private struct DogAPIResponse: Decodable {
    let message: String
    let status: String
}

enum DogServiceError: LocalizedError {
    case badResponse
    case missingAsset

    var errorDescription: String? {
        switch self {
        case .badResponse:
            return "Could not download the dog picture."
        case .missingAsset:
            return "Add DemoDog and DemoDog2 to Assets."
        }
    }
}

@MainActor
protocol DogAPIServiceProtocol {
    func fetchRandomDog() async throws -> DogPicture
}

@MainActor
final class DogAPIService: DogAPIServiceProtocol {
    func fetchRandomDog() async throws -> DogPicture {
        let url = URL(
            string: "https://dog.ceo/api/breeds/image/random"
        )!

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let http = response as? HTTPURLResponse,
              http.statusCode == 200 else {
            throw DogServiceError.badResponse
        }

        let result = try JSONDecoder().decode(
            DogAPIResponse.self,
            from: data
        )

        guard result.status == "success",
              let imageURL = URL(string: result.message) else {
            throw DogServiceError.badResponse
        }

        let (imageData, imageResponse) =
            try await URLSession.shared.data(from: imageURL)

        guard let http = imageResponse as? HTTPURLResponse,
              http.statusCode == 200,
              UIImage(data: imageData) != nil else {
            throw DogServiceError.badResponse
        }

        return DogPicture(
            imageData: imageData,
            sourceURL: result.message
        )
    }
}

@MainActor
final class FakeDogAPIService: DogAPIServiceProtocol {
    private var imageNumber = 0

    func fetchRandomDog() async throws -> DogPicture {
        let imageName = imageNumber.isMultiple(of: 2)
            ? "DemoDog" : "DemoDog2"

        imageNumber += 1

        guard let imageData =
                UIImage(named: imageName)?.pngData() else {
            throw DogServiceError.missingAsset
        }

        return DogPicture(
            imageData: imageData,
            sourceURL: "asset://\(imageName)"
        )
    }
}
