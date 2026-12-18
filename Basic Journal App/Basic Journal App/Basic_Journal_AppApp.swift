//
//  Basic_Journal_AppApp.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/8/26.
//


import SwiftUI
import SwiftData

@main
struct Basic_Journal_AppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Journal.self, Entry.self])
    }
}

