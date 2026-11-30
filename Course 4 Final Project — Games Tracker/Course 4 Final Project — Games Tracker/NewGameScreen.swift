//
//  NewGameScreen.swift
//  Course 4 Final Project — Games Tracker
//
//  Created by Cortney Anderson on 11/23/26.
//


import SwiftUI

struct NewGameScreen: View {
    @Environment(\.dismiss) private var dismiss

    var onSave: (Game) -> Void

    @State private var gameName = ""
    @State private var sortRule: ScoreRule = .highest
    @State private var winnerRule: ScoreRule = .highest
    @State private var players: [GamePlayer] = []
    @State private var showingAddPlayer = false

    var body: some View {
        Form {
            Section("Game Name") {
                TextField("Enter game name", text: $gameName)
            }

            Section("Sort players by:") {
                Picker("Sort players by", selection: $sortRule) {
                    ForEach(ScoreRule.allCases) { rule in
                        Text(rule.rawValue).tag(rule)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Who wins?") {
                Picker("Who wins", selection: $winnerRule) {
                    ForEach(ScoreRule.allCases) { rule in
                        Text(rule.rawValue).tag(rule)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Players") {
                ForEach(players) { player in
                    HStack(spacing: 20) {
                        Image(systemName: player.icon)
                            .font(.title)

                        Text(player.name)
                    }
                    .padding(.vertical, 8)
                    .transition(.opacity.combined(with: .slide))
                }
                .onDelete { offsets in
                    players.remove(atOffsets: offsets)
                }

                Button("Add Player") {
                    showingAddPlayer = true
                }
                .buttonStyle(GameButtonStyle())
            }
        }
        .navigationTitle("Add New Game")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    let newGame = Game(
                        name: gameName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ),
                        sortRule: sortRule,
                        winnerRule: winnerRule,
                        players: players
                    )

                    onSave(newGame)
                    dismiss()
                }
                .disabled(
                    gameName.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            NavigationStack {
                AddPlayerScreen { player in
                    withAnimation(.easeInOut(duration: 0.25)) {
                        players.append(player)
                    }
                }
            }
        }
    }
}
