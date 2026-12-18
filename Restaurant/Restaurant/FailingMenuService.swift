//
//  FailingMenuService.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//


import Foundation

struct FailingMenuService: MenuServiceProtocol {

    func fetchCategories() async throws -> [String] {
        throw NetworkError.badStatusCode(500)
    }

    func fetchMenuItems(category: String) async throws -> [MenuItem] {
        throw NetworkError.badStatusCode(500)
    }

    func submitOrder(menuIDs: [Int]) async throws -> Int {
        throw NetworkError.badStatusCode(500)
    }
}
