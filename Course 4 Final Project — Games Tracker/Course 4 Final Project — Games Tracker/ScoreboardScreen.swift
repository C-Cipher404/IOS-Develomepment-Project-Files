//
//  ScoreboardScreen.swift
//  Course 4 Final Project — Games Tracker
//
//  Created by Cortney Anderson on 11/24/26.
//


import SwiftUI

struct ScoreboardScreen: View {
    var viewModel: GamesViewModel
    let gameID: UUID

    @State private var showingAddPlayer = false

    var body: some View {
        List {
            if let game = viewModel.game(for: gameID) {
                Section {
                    ForEach(viewModel.sortedPlayers(for: gameID)) { player in
                        HStack(spacing: 12) {
                            Image(systemName: player.icon)
                                .font(.title)
                                .frame(width: 35)

                            Text(player.name)
                                .lineLimit(1)

                            Spacer(minLength: 4)

                            Stepper(
                                "Score",
                                value: scoreBinding(for: player.id),
                                in: 0...9999
                            )
                            .labelsHidden()

                            Text("\(player.score)")
                                .font(.headline)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .frame(minWidth: 35, alignment: .trailing)
                        }
                        .padding(.vertical, 12)
                    }
                    .onDelete { offsets in
                        withAnimation {
                            viewModel.deletePlayers(
                                in: gameID,
                                at: offsets
                            )
                        }
                    }
                } header: {
                    Text("\(game.name) — Current winner: \(game.currentWinner)")
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Scoreboard")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddPlayer = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            NavigationStack {
                AddPlayerScreen { player in
                    withAnimation {
                        viewModel.addPlayer(player, to: gameID)
                    }
                }
            }
        }
    }

    private func scoreBinding(for playerID: UUID) -> Binding<Int> {
        Binding(
            get: {
                viewModel.game(for: gameID)?
                    .players.first(where: { $0.id == playerID })?
                    .score ?? 0
            },
            set: { newScore in
                withAnimation(.easeInOut(duration: 0.25)) {
                    viewModel.updateScore(
                        for: playerID,
                        in: gameID,
                        to: newScore
                    )
                }
            }
        )
    }
}
