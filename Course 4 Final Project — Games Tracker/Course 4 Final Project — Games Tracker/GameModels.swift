//
//  GameModels.swift
//  Course 4 Final Project — Games Tracker
//
//  Created by Cortney Anderson on 11/23/26.
//



import SwiftUI

enum ScoreRule: String, CaseIterable, Identifiable {
    case highest = "Highest Score"
    case lowest = "Lowest Score"

    var id: Self { self }
}

struct GamePlayer: Identifiable {
    let id = UUID()
    var name: String
    var icon: String = "person.crop.circle.fill"
    var score: Int = 0
}

struct Game: Identifiable {
    let id = UUID()
    var name: String
    var sortRule: ScoreRule = .highest
    var winnerRule: ScoreRule = .highest
    var players: [GamePlayer] = []

    var currentWinner: String {
        guard !players.isEmpty else {
            return "No players yet"
        }

        let winner: GamePlayer?

        if winnerRule == .highest {
            winner = players.max { $0.score < $1.score }
        } else {
            winner = players.min { $0.score < $1.score }
        }

        return winner?.name ?? "No winner"
    }
}

extension Game {
    static let samples: [Game] = [
        Game(
            name: "Hearts",
            players: [
                GamePlayer(name: "Player 1", score: 22),
                GamePlayer(name: "Player 2", score: 15)
            ]
        ),
        Game(
            name: "Golf",
            players: [
                GamePlayer(name: "Player 1", score: 18),
                GamePlayer(name: "Player 2", score: 12)
            ]
        ),
        Game(
            name: "Dice",
            players: [
                GamePlayer(name: "Player 1", score: 30),
                GamePlayer(name: "Player 2", score: 20)
            ]
        ),
        Game(
            name: "Rummy",
            players: [
                GamePlayer(name: "Player 1", score: 50),
                GamePlayer(name: "Player 2", score: 35)
            ]
        )
    ]
}
