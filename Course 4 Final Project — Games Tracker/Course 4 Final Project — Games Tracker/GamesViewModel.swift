//
//  GamesViewModel.swift
//  Course 4 Final Project — Games Tracker
//
//  Created by Cortney Anderson on 11/23/26.
//


import SwiftUI
import Observation

@Observable
class GamesViewModel {
    var games = Game.samples

    func addGame(_ game: Game) {
        games.append(game)
    }

    func deleteGames(at offsets: IndexSet) {
        games.remove(atOffsets: offsets)
    }

    func moveGames(from source: IndexSet, to destination: Int) {
        games.move(fromOffsets: source, toOffset: destination)
    }

    func game(for id: UUID) -> Game? {
        games.first { $0.id == id }
    }

    func sortedPlayers(for gameID: UUID) -> [GamePlayer] {
        guard let game = game(for: gameID) else {
            return []
        }

        return game.players.sorted { first, second in
            if first.score == second.score {
                return first.name < second.name
            }

            if game.sortRule == .highest {
                return first.score > second.score
            } else {
                return first.score < second.score
            }
        }
    }

    func addPlayer(_ player: GamePlayer, to gameID: UUID) {
        guard let index = games.firstIndex(where: {
            $0.id == gameID
        }) else {
            return
        }

        games[index].players.append(player)
    }

    func updateScore(
        for playerID: UUID,
        in gameID: UUID,
        to newScore: Int
    ) {
        guard let gameIndex = games.firstIndex(where: {
            $0.id == gameID
        }) else {
            return
        }

        guard let playerIndex = games[gameIndex].players.firstIndex(where: {
            $0.id == playerID
        }) else {
            return
        }

        games[gameIndex].players[playerIndex].score = max(0, newScore)
    }

    func deletePlayers(in gameID: UUID, at offsets: IndexSet) {
        let sorted = sortedPlayers(for: gameID)
        let idsToDelete = Set(offsets.map { sorted[$0].id })

        guard let gameIndex = games.firstIndex(where: {
            $0.id == gameID
        }) else {
            return
        }

        games[gameIndex].players.removeAll {
            idsToDelete.contains($0.id)
        }
    }
}
