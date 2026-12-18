//
//  OrderViewModel.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//

import Foundation
import Observation

@MainActor
@Observable
class OrderViewModel {
    var orderItems: [MenuItem]
    var prepTime: Int?
    var errorMessage: String?
    var isSubmitting = false

    private let menuService: any MenuServiceProtocol

    init(
        menuService: any MenuServiceProtocol = MenuService(),
        orderItems: [MenuItem] = []
    ) {
        self.menuService = menuService
        self.orderItems = orderItems
    }

    var total: Double {
        orderItems.reduce(0) { $0 + $1.price }
    }

    func addItem(_ item: MenuItem) {
        orderItems.append(item)
    }

    func deleteItems(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            orderItems.remove(at: index)
        }
    }

    func submitOrder() async {
        guard !orderItems.isEmpty, !isSubmitting else {
            return
        }

        isSubmitting = true
        prepTime = nil
        errorMessage = nil

        defer {
            isSubmitting = false
        }

        do {
            let ids = orderItems.map { $0.id }

            let minutes = try await menuService.submitOrder(
                menuIDs: ids
            )

            prepTime = minutes
            orderItems.removeAll()

        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
