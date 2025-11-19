//
//  ScoresViewModel.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import SwiftUI
import Combine

class ScoresViewModel: ObservableObject {
    @Published var achievements: [Achievement] = Achievement.allAchievements
    @Published var showCelebration = false
    @Published var newlyUnlockedAchievement: Achievement?
    
    let scoreService: ScoreService
    private let achievementsKey = "circuitarcade_achievements"
    
    init(scoreService: ScoreService) {
        self.scoreService = scoreService
        loadAchievements()
    }
    
    func checkAndUnlockAchievements(score: Int, gamesPlayed: Int) {
        var hasNewAchievements = false
        
        for i in 0..<achievements.count {
            if !achievements[i].isUnlocked {
                var shouldUnlock = false
                
                // Check score-based achievements
                if let requiredScore = achievements[i].requiredScore, score >= requiredScore {
                    shouldUnlock = true
                }
                
                // Check games played achievements
                if achievements[i].id == "first_score" && gamesPlayed >= 1 {
                    shouldUnlock = true
                } else if achievements[i].id == "games_10" && gamesPlayed >= 10 {
                    shouldUnlock = true
                } else if achievements[i].id == "games_50" && gamesPlayed >= 50 {
                    shouldUnlock = true
                } else if achievements[i].id == "games_100" && gamesPlayed >= 100 {
                    shouldUnlock = true
                }
                
                if shouldUnlock {
                    achievements[i].isUnlocked = true
                    achievements[i].unlockedAt = Date()
                    hasNewAchievements = true
                    newlyUnlockedAchievement = achievements[i]
                }
            }
        }
        
        if hasNewAchievements {
            saveAchievements()
            showCelebration = true
        }
    }
    
    func getUnlockedAchievements() -> [Achievement] {
        return achievements.filter { $0.isUnlocked }
    }
    
    func getLockedAchievements() -> [Achievement] {
        return achievements.filter { !$0.isUnlocked }
    }
    
    func resetAchievements() {
        achievements = Achievement.allAchievements
        saveAchievements()
    }
    
    private func saveAchievements() {
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: achievementsKey)
        }
    }
    
    private func loadAchievements() {
        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        }
    }
}

