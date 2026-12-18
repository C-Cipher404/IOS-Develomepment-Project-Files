//
//  SavedDog.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/15/26.
//


import Foundation
import SwiftData

@Model
final class SavedDog {
    var id: UUID
    var name: String
    @Attribute(.externalStorage) var imageData: Data
    var sourceURL: String
    var createdAt: Date

    init(name: String, imageData: Data, sourceURL: String) {
        self.id = UUID()
        self.name = name
        self.imageData = imageData
        self.sourceURL = sourceURL
        self.createdAt = Date()
    }
}
