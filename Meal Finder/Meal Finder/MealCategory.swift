//
//  MealCategory.swift
//  Meal Finder
//
//  Created by Cortney Anderson on 12/1/26.
//


import Foundation

struct MealCategory: Codable {
    let idCategory: String
    let strCategory: String
    let strCategoryThumb: String
    let strCategoryDescription: String
}

struct CategoryListResponse: Codable {
    let categories: [MealCategory]
}
