//
//  Untitled.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/11/26.
//


import Foundation
import SwiftData

@Model
final class Journal {
    var id: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Entry.journal)
    var entries: [Entry] = []

    init(title: String) {
        self.id = UUID()
        self.title = title
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
