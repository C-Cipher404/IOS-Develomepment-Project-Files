//
//  EarthExplorer_Project_5App.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/14/26.
//


import SwiftUI
import SwiftData

@main
struct EarthExplorer_Project_5App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(
            for: [SavedDog.self, CachedNobelYear.self]
        )
    }
}
