//
//  ContentView.swift
//  Course 4 Final Project — Games Tracker
//
//  Created by Cortney Anderson on 11/23/26.
//


import SwiftUI

struct ContentView: View {
    @State private var viewModel = GamesViewModel()
    @State private var showingAddGame = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.games) { game in
                    NavigationLink {
                        ScoreboardScreen(
                            viewModel: viewModel,
                            gameID: game.id
                        )
                    } label: {
                        HStack(spacing: 20) {
                            Image(systemName: "die.face.5.fill")
                                .font(.system(size: 40))

                            Text(game.name)
                                .font(.headline)

                            Spacer(minLength: 8)

                            Text("Current winner: \(game.currentWinner)")
                                .font(.subheadline)
                        }
                        .frame(minHeight: 100)
                    }
                }
                .onDelete(perform: viewModel.deleteGames)
                .onMove(perform: viewModel.moveGames)
            }
            .listStyle(.plain)
            .navigationTitle("Games")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddGame = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddGame) {
                NavigationStack {
                    NewGameScreen { game in
                        withAnimation(.easeInOut(duration: 0.25)) {
                            viewModel.addGame(game)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

