//
//  ContentView.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/14/26.
//


import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {

            Tab("Dogs", systemImage: "pawprint.fill") {
                DogView()
            }

            Tab(
                "Representatives",
                systemImage: "building.columns.fill"
            ) {
                RepresentativesView()
            }

            Tab("Nobel Prizes", systemImage: "medal.fill") {
                NobelView()
            }
        }
        .tint(AlienTheme.green)
        .toolbarBackground(
            AlienTheme.mint,
            for: .tabBar
        )
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    let schema = Schema([
        SavedDog.self,
        CachedNobelYear.self
    ])

    let configuration = ModelConfiguration(
        schema: schema,
        isStoredInMemoryOnly: true
    )

    let previewContainer = try! ModelContainer(
        for: schema,
        configurations: [configuration]
    )

    ContentView()
        .modelContainer(previewContainer)
}
