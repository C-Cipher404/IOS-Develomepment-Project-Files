//
//  CachedNobelYear.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/15/26.
//


import Foundation
import SwiftData

@Model
final class CachedNobelYear {
    var year: Int
    var winnersJSON: Data
    var cachedAt: Date

    init(year: Int, winnersJSON: Data) {
        self.year = year
        self.winnersJSON = winnersJSON
        self.cachedAt = Date()
    }
}
