//
//  CategoryListViewModel.swift
//  Meal Finder
//
//  Created by Cortney Anderson on 12/2/26.
//

import Foundation
import Observation

enum NetworkError: Error, LocalizedError {
    case badStatusCode(Int)

    var errorDescription: String? {
        switch self {
        case .badStatusCode(let code):
            return "The server returned error \(code)."
        }
    }
}

enum CategoryListState {
    case loading
    case loaded([MealCategory])
    case failed(String)
}

@MainActor
@Observable
class CategoryListViewModel {
    var state: CategoryListState = .loading

    func loadCategories() async {
        state = .loading

        let categoriesURL = URL(
            string: "https://www.themealdb.com/api/json/v1/1/categories.php"
        )!

        do {
            let (data, response) = try await URLSession.shared.data(
                from: categoriesURL
            )

            guard let httpResponse = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }

            guard httpResponse.statusCode == 200 else {
                throw NetworkError.badStatusCode(httpResponse.statusCode)
            }

            let decodedResponse = try JSONDecoder().decode(
                CategoryListResponse.self,
                from: data
            )

            state = .loaded(decodedResponse.categories)

        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
