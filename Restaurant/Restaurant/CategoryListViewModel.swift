//
//  CategoryListViewModel.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import Foundation
import Observation

enum CategoryListState {
    case loading
    case loaded([String])
    case failed(String)
}

@MainActor
@Observable
class CategoryListViewModel {
    var state: CategoryListState = .loading

    private let menuService: any MenuServiceProtocol

    init(menuService: any MenuServiceProtocol = MenuService()) {
        self.menuService = menuService
    }

    func loadCategories() async {
        state = .loading

        do {
            let categories = try await menuService.fetchCategories()
            state = .loaded(categories)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
