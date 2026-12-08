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

    init(title: String, body: String) {
        self.id = UUID()
        self.title = title
        self.body = body
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
