//
//  SlowMenuService.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//


import Foundation

struct SlowMenuService: MenuServiceProtocol {

    func fetchCategories() async throws -> [String] {
        try await Task.sleep(for: .seconds(60))
        return try await FakeMenuService().fetchCategories()
    }

    func fetchMenuItems(category: String) async throws -> [MenuItem] {
        try await Task.sleep(for: .seconds(60))
        return try await FakeMenuService().fetchMenuItems(
            category: category
        )
    }

    func submitOrder(menuIDs: [Int]) async throws -> Int {
        try await Task.sleep(for: .seconds(60))
        return 15
    }
}
