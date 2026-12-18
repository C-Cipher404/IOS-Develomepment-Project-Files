//
//  Entry.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/8/26.
//


import Foundation
import SwiftData

@Model
final class Entry {
    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date

    var journal: Journal?

    init(
        title: String,
        body: String,
        createdAt: Date = Date(),
        journal: Journal? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.updatedAt = createdAt
        self.journal = journal
    }
}

