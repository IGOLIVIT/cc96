//
//  ScoreService.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import Combine

class ScoreService: ObservableObject {
    @Published var scores: [Score] = []
    @Published var highScore: Int = 0
    
    private let scoresKey = "circuitarcade_scores"
    private let highScoreKey = "circuitarcade_highscore"
    
    init() {
        loadScores()
        loadHighScore()
    }
    
    func addScore(_ gameSession: GameSession) {
        let totalPowerUps = gameSession.powerUpsCollected.values.reduce(0, +)
        
        let newScore = Score(
            value: gameSession.score,
            date: gameSession.startTime,
            duration: gameSession.duration,
            powerUpsUsed: totalPowerUps,
            obstaclesAvoided: gameSession.obstaclesAvoided
        )
        
        scores.append(newScore)
        scores.sort { $0.value > $1.value }
        
        // Keep only top 50 scores
        if scores.count > 50 {
            scores = Array(scores.prefix(50))
        }
        
        // Update high score
        if newScore.value > highScore {
            highScore = newScore.value
            saveHighScore()
        }
        
        saveScores()
    }
    
    func getTopScores(limit: Int = 10) -> [Score] {
        return Array(scores.prefix(limit))
    }
    
    func clearAllScores() {
        scores.removeAll()
        highScore = 0
        saveScores()
        saveHighScore()
    }
    
    private func saveScores() {
        if let encoded = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(encoded, forKey: scoresKey)
        }
    }
    
    private func loadScores() {
        if let data = UserDefaults.standard.data(forKey: scoresKey),
           let decoded = try? JSONDecoder().decode([Score].self, from: data) {
            scores = decoded
        }
    }
    
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: highScoreKey)
    }
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: highScoreKey)
    }
}

