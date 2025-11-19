//
//  GameViewModel.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var gameObjects: [GameObject] = []
    @Published var showGameOver = false
    @Published var isPaused = false
    
    let gameService: GameService
    let scoreService: ScoreService
    
    private var timer: Timer?
    private var spawnTimer: Timer?
    private var powerUpTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    init(gameService: GameService, scoreService: ScoreService) {
        self.gameService = gameService
        self.scoreService = scoreService
    }
    
    func startGame() {
        gameService.startGame()
        gameObjects.removeAll()
        showGameOver = false
        isPaused = false
        
        startGameLoop()
        startSpawning()
    }
    
    func pauseGame() {
        isPaused.toggle()
        
        if isPaused {
            timer?.invalidate()
            spawnTimer?.invalidate()
            powerUpTimer?.invalidate()
        } else {
            startGameLoop()
            startSpawning()
        }
    }
    
    func endGame() {
        timer?.invalidate()
        spawnTimer?.invalidate()
        powerUpTimer?.invalidate()
        
        if let session = gameService.endGame() {
            scoreService.addScore(session)
        }
        
        showGameOver = true
    }
    
    func restartGame() {
        gameService.resetGame()
        startGame()
    }
    
    private func startGameLoop() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            guard let self = self, !self.isPaused else { return }
            
            self.updateGameObjects()
            self.checkCollisions()
            self.gameService.updatePowerUpStatus()
        }
    }
    
    private func startSpawning() {
        updateSpawnTimers()
    }
    
    private func updateSpawnTimers() {
        // Invalidate old timers
        spawnTimer?.invalidate()
        powerUpTimer?.invalidate()
        
        let levelConfig = gameService.getLevelConfig()
        
        // Spawn obstacles with dynamic interval
        spawnTimer = Timer.scheduledTimer(withTimeInterval: levelConfig.obstacleSpawnInterval, repeats: true) { [weak self] _ in
            guard let self = self, !self.isPaused else { return }
            self.spawnObstacle()
        }
        
        // Spawn power-ups with dynamic interval
        powerUpTimer = Timer.scheduledTimer(withTimeInterval: levelConfig.powerUpSpawnInterval, repeats: true) { [weak self] _ in
            guard let self = self, !self.isPaused else { return }
            self.spawnPowerUp()
        }
    }
    
    private func updateGameObjects() {
        gameObjects = gameObjects.filter { object in
            // Remove objects that have moved off screen
            return object.position.y < 1.2
        }
        
        // Move objects down
        for i in 0..<gameObjects.count {
            gameObjects[i].position.y += 0.01 * gameService.gameSpeed
        }
    }
    
    private func checkCollisions() {
        let playerPos = gameService.playerPosition
        let collisionRadius: CGFloat = 0.05
        
        for (index, object) in gameObjects.enumerated() {
            let actualRadius = collisionRadius * (object.size?.scale ?? 1.0)
            let distance = sqrt(
                pow(playerPos.x - object.position.x, 2) +
                pow(playerPos.y - object.position.y, 2)
            )
            
            if distance < actualRadius {
                switch object.type {
                case .obstacle:
                    if !gameService.hasActiveShield() {
                        HapticService.shared.obstacleCollision()
                        endGame()
                        HapticService.shared.gameOver()
                        return
                    } else {
                        // Shield absorbed the hit
                        gameObjects.remove(at: index)
                        gameService.activePowerUps.removeValue(forKey: .shield)
                        HapticService.shared.shieldAbsorbed()
                    }
                    
                case .powerUp(let powerUpType):
                    gameService.collectPowerUp(powerUpType)
                    gameObjects.remove(at: index)
                    gameService.addScore(20)
                    HapticService.shared.powerUpCollected()
                }
            }
            
            // Score for avoiding obstacles
            if object.type.isObstacle && object.position.y > playerPos.y + 0.1 && !object.hasBeenAvoided {
                gameObjects[index].hasBeenAvoided = true
                let points = object.size?.points ?? 10
                gameService.addScore(points)
                HapticService.shared.scoreIncrement()
                
                // Update spawn timers if level changed
                if gameService.currentLevel != (gameService.score / 500) + 1 {
                    updateSpawnTimers()
                }
            }
        }
    }
    
    private func spawnObstacle() {
        let randomX = CGFloat.random(in: 0.1...0.9)
        let levelConfig = gameService.getLevelConfig()
        
        // Select random obstacle type from available types
        let randomObstacleType = levelConfig.availableObstacles.randomElement() ?? .circuitSpike
        
        // Select random size from available sizes
        let randomSize = levelConfig.obstacleSizes.randomElement() ?? .medium
        
        let obstacle = GameObject(
            type: .obstacle(randomObstacleType),
            position: CGPoint(x: randomX, y: -0.1),
            size: randomSize
        )
        
        gameObjects.append(obstacle)
    }
    
    private func spawnPowerUp() {
        let randomX = CGFloat.random(in: 0.1...0.9)
        let randomPowerUpType = PowerUpType.allCases.randomElement() ?? .speedBoost
        
        let powerUp = GameObject(
            type: .powerUp(randomPowerUpType),
            position: CGPoint(x: randomX, y: -0.1)
        )
        
        gameObjects.append(powerUp)
    }
    
    deinit {
        timer?.invalidate()
        spawnTimer?.invalidate()
        powerUpTimer?.invalidate()
    }
}

struct GameObject: Identifiable {
    let id = UUID()
    var type: GameObjectType
    var position: CGPoint
    var size: ObstacleSize?
    var hasBeenAvoided = false
}

enum GameObjectType {
    case obstacle(ObstacleType)
    case powerUp(PowerUpType)
    
    var isObstacle: Bool {
        if case .obstacle = self {
            return true
        }
        return false
    }
}

