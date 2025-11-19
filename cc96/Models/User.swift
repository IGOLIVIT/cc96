//
//  User.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation

struct User: Codable {
    var id: UUID
    var name: String
    var hasCompletedOnboarding: Bool
    var totalGamesPlayed: Int
    var highScore: Int
    var achievements: [Achievement]
    var createdAt: Date
    
    init(id: UUID = UUID(), name: String = "Player", hasCompletedOnboarding: Bool = false, totalGamesPlayed: Int = 0, highScore: Int = 0, achievements: [Achievement] = [], createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.totalGamesPlayed = totalGamesPlayed
        self.highScore = highScore
        self.achievements = achievements
        self.createdAt = createdAt
    }
}

struct Achievement: Codable, Identifiable {
    var id: String
    var title: String
    var description: String
    var iconName: String
    var isUnlocked: Bool
    var unlockedAt: Date?
    var requiredScore: Int?
    
    static let allAchievements: [Achievement] = [
        Achievement(id: "first_score", title: "First Steps", description: "Complete your first game", iconName: "star.fill", isUnlocked: false, requiredScore: 0),
        Achievement(id: "score_100", title: "Circuit Novice", description: "Reach a score of 100", iconName: "bolt.fill", isUnlocked: false, requiredScore: 100),
        Achievement(id: "score_500", title: "Power Surge", description: "Reach a score of 500", iconName: "bolt.circle.fill", isUnlocked: false, requiredScore: 500),
        Achievement(id: "score_1000", title: "Circuit Master", description: "Reach a score of 1000", iconName: "bolt.shield.fill", isUnlocked: false, requiredScore: 1000),
        Achievement(id: "score_2000", title: "Electric Legend", description: "Reach a score of 2000", iconName: "crown.fill", isUnlocked: false, requiredScore: 2000),
        Achievement(id: "games_10", title: "Dedicated", description: "Play 10 games", iconName: "flame.fill", isUnlocked: false, requiredScore: nil),
        Achievement(id: "games_50", title: "Persistent", description: "Play 50 games", iconName: "flame.circle.fill", isUnlocked: false, requiredScore: nil),
        Achievement(id: "games_100", title: "Unstoppable", description: "Play 100 games", iconName: "infinity.circle.fill", isUnlocked: false, requiredScore: nil)
    ]
}

