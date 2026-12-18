//
//  FakeMenuService.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//


import Foundation

struct FakeMenuService: MenuServiceProtocol {

    static let sampleItems: [MenuItem] = [
        MenuItem(
            id: 1,
            name: "Spaghetti and Meatballs",
            description: "Spaghetti with meatballs and tomato sauce.",
            price: 9.00,
            category: "entrees",
            imageUrl: "http://localhost:8080/images/1.png"
        ),
        MenuItem(
            id: 2,
            name: "Margherita Pizza",
            description: "Pizza with tomato sauce, mozzarella, and basil.",
            price: 10.00,
            category: "entrees",
            imageUrl: "http://localhost:8080/images/2.png"
        ),
        MenuItem(
            id: 5,
            name: "Chicken Noodle Soup",
            description: "Chicken soup with noodles and vegetables.",
            price: 3.50,
            category: "soups",
            imageUrl: "http://localhost:8080/images/5.png"
        ),
        MenuItem(
            id: 6,
            name: "Italian Salad",
            description: "Fresh lettuce, tomatoes, olives, and onions.",
            price: 5.00,
            category: "salads",
            imageUrl: "http://localhost:8080/images/6.png"
        )
    ]

    func fetchCategories() async throws -> [String] {
        ["entrees", "soups", "salads"]
    }

    func fetchMenuItems(category: String) async throws -> [MenuItem] {
        Self.sampleItems.filter { $0.category == category }
    }

    func submitOrder(menuIDs: [Int]) async throws -> Int {
        return 15
    }
}
