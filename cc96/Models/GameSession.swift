//
//  GameSession.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation

struct GameSession: Codable, Identifiable {
    var id: UUID
    var score: Int
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval
    var powerUpsCollected: [PowerUpType: Int]
    var obstaclesAvoided: Int
    
    init(id: UUID = UUID(), score: Int = 0, startTime: Date = Date(), endTime: Date? = nil, duration: TimeInterval = 0, powerUpsCollected: [PowerUpType: Int] = [:], obstaclesAvoided: Int = 0) {
        self.id = id
        self.score = score
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.powerUpsCollected = powerUpsCollected
        self.obstaclesAvoided = obstaclesAvoided
    }
    
    mutating func end() {
        self.endTime = Date()
        if let endTime = self.endTime {
            self.duration = endTime.timeIntervalSince(startTime)
        }
    }
}

enum PowerUpType: String, Codable, CaseIterable {
    case speedBoost = "Speed Boost"
    case shield = "Shield"
    case scoreMultiplier = "Score Multiplier"
    case slowMotion = "Slow Motion"
    
    var iconName: String {
        switch self {
        case .speedBoost:
            return "hare.fill"
        case .shield:
            return "shield.fill"
        case .scoreMultiplier:
            return "star.circle.fill"
        case .slowMotion:
            return "clock.fill"
        }
    }
    
    var color: String {
        switch self {
        case .speedBoost:
            return "yellow"
        case .shield:
            return "blue"
        case .scoreMultiplier:
            return "purple"
        case .slowMotion:
            return "cyan"
        }
    }
}

enum ObstacleType: String, CaseIterable {
    case circuitSpike = "Circuit Spike"
    case roamingVirus = "Roaming Virus"
    case electricWall = "Electric Wall"
    case dataCorruption = "Data Corruption"
    
    var iconName: String {
        switch self {
        case .circuitSpike:
            return "bolt.trianglebadge.exclamationmark.fill"
        case .roamingVirus:
            return "ant.fill"
        case .electricWall:
            return "rectangle.fill"
        case .dataCorruption:
            return "xmark.octagon.fill"
        }
    }
}

