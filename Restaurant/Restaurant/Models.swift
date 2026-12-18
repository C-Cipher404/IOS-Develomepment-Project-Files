//
//  Models.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import Foundation

struct CategoriesResponse: Codable {
    let categories: [String]
}

struct MenuResponse: Codable {
    let items: [MenuItem]
}

struct MenuItem: Codable, Identifiable, Sendable {
    let id: Int
    let name: String
    let description: String
    let price: Double
    let category: String
    let imageUrl: String
}

struct OrderRequest: Encodable {
    let menuIds: [Int]
}

struct OrderResponse: Decodable {
    let preparationTime: Int

    enum CodingKeys: String, CodingKey {
        case preparationTime = "preparation_time"
    }
}
