//
//  GameService.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import SwiftUI
import Combine

class GameService: ObservableObject {
    @Published var currentSession: GameSession?
    @Published var isGameActive = false
    @Published var score = 0
    @Published var currentLevel = 1
    @Published var activePowerUps: [PowerUpType: Date] = [:]
    @Published var gameSpeed: Double = 1.0
    @Published var playerPosition = CGPoint(x: 0.5, y: 0.8)
    
    private var baseSpeed: Double = 1.0
    private var difficultyMultiplier: Double = 1.0
    
    func startGame() {
        currentSession = GameSession()
        isGameActive = true
        score = 0
        currentLevel = 1
        activePowerUps.removeAll()
        gameSpeed = baseSpeed
        playerPosition = CGPoint(x: 0.5, y: 0.8)
        difficultyMultiplier = 1.0
    }
    
    func endGame() -> GameSession? {
        isGameActive = false
        currentSession?.score = score
        currentSession?.end()
        
        let session = currentSession
        currentSession = nil
        activePowerUps.removeAll()
        
        return session
    }
    
    func addScore(_ points: Int) {
        let multiplier = activePowerUps[.scoreMultiplier] != nil ? 2 : 1
        score += points * multiplier
        
        // Update level based on score
        updateLevel()
        
        // Increase difficulty as score increases
        difficultyMultiplier = 1.0 + Double(score) / 1000.0
        updateGameSpeed()
    }
    
    private func updateLevel() {
        let newLevel = (score / 500) + 1 // New level every 500 points
        if newLevel > currentLevel {
            currentLevel = min(newLevel, 10) // Max level 10
        }
    }
    
    func getLevelConfig() -> LevelConfig {
        return LevelConfig.getConfig(for: currentLevel)
    }
    
    func collectPowerUp(_ type: PowerUpType) {
        activePowerUps[type] = Date().addingTimeInterval(5.0) // 5 seconds duration
        
        if var session = currentSession {
            session.powerUpsCollected[type, default: 0] += 1
            currentSession = session
        }
        
        updateGameSpeed()
    }
    
    func avoidObstacle() {
        if var session = currentSession {
            session.obstaclesAvoided += 1
            currentSession = session
        }
        addScore(10)
    }
    
    func updatePowerUpStatus() {
        let now = Date()
        activePowerUps = activePowerUps.filter { $0.value > now }
        updateGameSpeed()
    }
    
    private func updateGameSpeed() {
        let levelConfig = getLevelConfig()
        var speed = baseSpeed * difficultyMultiplier * levelConfig.speedMultiplier
        
        if activePowerUps[.speedBoost] != nil {
            speed *= 1.5
        }
        
        if activePowerUps[.slowMotion] != nil {
            speed *= 0.5
        }
        
        gameSpeed = speed
    }
    
    func movePlayer(to position: CGPoint) {
        // Clamp position to screen bounds
        playerPosition = CGPoint(
            x: max(0.1, min(0.9, position.x)),
            y: max(0.1, min(0.9, position.y))
        )
    }
    
    func hasActiveShield() -> Bool {
        return activePowerUps[.shield] != nil
    }
    
    func resetGame() {
        currentSession = nil
        isGameActive = false
        score = 0
        currentLevel = 1
        activePowerUps.removeAll()
        gameSpeed = baseSpeed
        playerPosition = CGPoint(x: 0.5, y: 0.8)
        difficultyMultiplier = 1.0
    }
}

// Level configuration system
struct LevelConfig {
    let level: Int
    let speedMultiplier: Double
    let obstacleSpawnInterval: Double
    let powerUpSpawnInterval: Double
    let availableObstacles: [ObstacleType]
    let obstacleSizes: [ObstacleSize]
    let name: String
    let color: String
    
    static func getConfig(for level: Int) -> LevelConfig {
        switch level {
        case 1:
            return LevelConfig(
                level: 1,
                speedMultiplier: 1.0,
                obstacleSpawnInterval: 1.8,
                powerUpSpawnInterval: 6.0,
                availableObstacles: [.circuitSpike],
                obstacleSizes: [.small, .medium],
                name: "Beginner",
                color: "01A2FF"
            )
        case 2:
            return LevelConfig(
                level: 2,
                speedMultiplier: 1.1,
                obstacleSpawnInterval: 1.6,
                powerUpSpawnInterval: 5.5,
                availableObstacles: [.circuitSpike, .roamingVirus],
                obstacleSizes: [.small, .medium],
                name: "Novice",
                color: "00D4FF"
            )
        case 3:
            return LevelConfig(
                level: 3,
                speedMultiplier: 1.2,
                obstacleSpawnInterval: 1.4,
                powerUpSpawnInterval: 5.0,
                availableObstacles: [.circuitSpike, .roamingVirus, .electricWall],
                obstacleSizes: [.small, .medium, .large],
                name: "Intermediate",
                color: "00BFFF"
            )
        case 4:
            return LevelConfig(
                level: 4,
                speedMultiplier: 1.3,
                obstacleSpawnInterval: 1.3,
                powerUpSpawnInterval: 4.8,
                availableObstacles: [.circuitSpike, .roamingVirus, .electricWall],
                obstacleSizes: [.medium, .large],
                name: "Advanced",
                color: "1E90FF"
            )
        case 5:
            return LevelConfig(
                level: 5,
                speedMultiplier: 1.4,
                obstacleSpawnInterval: 1.2,
                powerUpSpawnInterval: 4.5,
                availableObstacles: [.circuitSpike, .roamingVirus, .electricWall, .dataCorruption],
                obstacleSizes: [.small, .medium, .large],
                name: "Expert",
                color: "4169E1"
            )
        case 6:
            return LevelConfig(
                level: 6,
                speedMultiplier: 1.5,
                obstacleSpawnInterval: 1.1,
                powerUpSpawnInterval: 4.2,
                availableObstacles: ObstacleType.allCases,
                obstacleSizes: [.medium, .large, .huge],
                name: "Master",
                color: "0000FF"
            )
        case 7:
            return LevelConfig(
                level: 7,
                speedMultiplier: 1.6,
                obstacleSpawnInterval: 1.0,
                powerUpSpawnInterval: 4.0,
                availableObstacles: ObstacleType.allCases,
                obstacleSizes: [.large, .huge],
                name: "Champion",
                color: "8A2BE2"
            )
        case 8:
            return LevelConfig(
                level: 8,
                speedMultiplier: 1.7,
                obstacleSpawnInterval: 0.9,
                powerUpSpawnInterval: 3.8,
                availableObstacles: ObstacleType.allCases,
                obstacleSizes: [.medium, .large, .huge],
                name: "Elite",
                color: "9400D3"
            )
        case 9:
            return LevelConfig(
                level: 9,
                speedMultiplier: 1.85,
                obstacleSpawnInterval: 0.8,
                powerUpSpawnInterval: 3.5,
                availableObstacles: ObstacleType.allCases,
                obstacleSizes: ObstacleSize.allCases,
                name: "Legendary",
                color: "FF00FF"
            )
        case 10...Int.max:
            return LevelConfig(
                level: 10,
                speedMultiplier: 2.0,
                obstacleSpawnInterval: 0.7,
                powerUpSpawnInterval: 3.0,
                availableObstacles: ObstacleType.allCases,
                obstacleSizes: ObstacleSize.allCases,
                name: "Impossible",
                color: "FF1493"
            )
        default:
            return getConfig(for: 1)
        }
    }
}

enum ObstacleSize: CaseIterable {
    case small
    case medium
    case large
    case huge
    
    var scale: CGFloat {
        switch self {
        case .small: return 0.7
        case .medium: return 1.0
        case .large: return 1.3
        case .huge: return 1.6
        }
    }
    
    var points: Int {
        switch self {
        case .small: return 8
        case .medium: return 10
        case .large: return 15
        case .huge: return 20
        }
    }
}
