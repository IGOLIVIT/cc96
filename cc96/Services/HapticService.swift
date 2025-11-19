//
//  HapticService.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import UIKit

class HapticService {
    static let shared = HapticService()
    
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator = UISelectionFeedbackGenerator()
    
    private init() {
        prepare()
    }
    
    func prepare() {
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }
    
    // Haptic feedback for different game events
    func powerUpCollected() {
        impactMedium.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.impactLight.impactOccurred()
        }
    }
    
    func obstacleCollision() {
        impactHeavy.impactOccurred()
    }
    
    func shieldAbsorbed() {
        impactMedium.impactOccurred()
    }
    
    func gameOver() {
        notificationGenerator.notificationOccurred(.error)
    }
    
    func achievementUnlocked() {
        notificationGenerator.notificationOccurred(.success)
    }
    
    func buttonTap() {
        selectionGenerator.selectionChanged()
    }
    
    func comboIncreased() {
        impactLight.impactOccurred()
    }
    
    func scoreIncrement() {
        impactLight.impactOccurred()
    }
}

