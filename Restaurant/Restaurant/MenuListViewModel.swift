//
//  MenuListViewModel.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//

import Foundation
import Observation

enum MenuListState {
    case loading
    case loaded([MenuItem])
    case failed(String)
}

@MainActor
@Observable
class MenuListViewModel {
    var state: MenuListState = .loading

    private let menuService: any MenuServiceProtocol

    init(menuService: any MenuServiceProtocol = MenuService()) {
        self.menuService = menuService
    }

    func loadMenu(for category: String) async {
        state = .loading

        do {
            let items = try await menuService.fetchMenuItems(
                category: category
            )
            state = .loaded(items)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
