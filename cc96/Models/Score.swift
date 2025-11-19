//
//  Score.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation

struct Score: Codable, Identifiable {
    var id: UUID
    var value: Int
    var date: Date
    var duration: TimeInterval
    var powerUpsUsed: Int
    var obstaclesAvoided: Int
    
    init(id: UUID = UUID(), value: Int, date: Date = Date(), duration: TimeInterval = 0, powerUpsUsed: Int = 0, obstaclesAvoided: Int = 0) {
        self.id = id
        self.value = value
        self.date = date
        self.duration = duration
        self.powerUpsUsed = powerUpsUsed
        self.obstaclesAvoided = obstaclesAvoided
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

