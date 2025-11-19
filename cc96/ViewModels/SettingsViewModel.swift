//
//  SettingsViewModel.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    // Audio
    @AppStorage("soundEnabled") var soundEnabled = true
    @AppStorage("musicEnabled") var musicEnabled = true
    @AppStorage("volumeLevel") var volumeLevel: Double = 0.7
    
    // Game
    @AppStorage("difficulty") var difficulty = DifficultyLevel.normal.rawValue
    @AppStorage("autoPause") var autoPause = false
    @AppStorage("showPowerUpHints") var showPowerUpHints = true
    @AppStorage("showComboCounter") var showComboCounter = true
    
    // Controls
    @AppStorage("hapticEnabled") var hapticEnabled = true
    @AppStorage("vibrateOnCollision") var vibrateOnCollision = true
    @AppStorage("touchSensitivity") var touchSensitivity: Double = 1.0
    
    // Visual
    @AppStorage("graphicsQuality") var graphicsQuality = GraphicsQuality.high.rawValue
    @AppStorage("particleEffects") var particleEffects = true
    @AppStorage("screenShake") var screenShake = true
    @AppStorage("showFPS") var showFPS = false
    
    // Accessibility
    @AppStorage("reduceMotion") var reduceMotion = false
    @AppStorage("highContrast") var highContrast = false
    @AppStorage("colorblindMode") var colorblindMode = false
    
    @Published var showResetConfirmation = false
    
    let scoreService: ScoreService
    let scoresViewModel: ScoresViewModel
    
    init(scoreService: ScoreService, scoresViewModel: ScoresViewModel) {
        self.scoreService = scoreService
        self.scoresViewModel = scoresViewModel
    }
    
    func resetAllData() {
        // Reset scores
        scoreService.clearAllScores()
        
        // Reset achievements
        scoresViewModel.resetAchievements()
        
        // Reset onboarding
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        
        // Reset all settings to defaults
        soundEnabled = true
        musicEnabled = true
        volumeLevel = 0.7
        difficulty = DifficultyLevel.normal.rawValue
        autoPause = false
        showPowerUpHints = true
        showComboCounter = true
        hapticEnabled = true
        vibrateOnCollision = true
        touchSensitivity = 1.0
        graphicsQuality = GraphicsQuality.high.rawValue
        particleEffects = true
        screenShake = true
        showFPS = false
        reduceMotion = false
        highContrast = false
        colorblindMode = false
    }
    
    func getGraphicsQualityValue() -> GraphicsQuality {
        return GraphicsQuality(rawValue: graphicsQuality) ?? .high
    }
    
    func setGraphicsQuality(_ quality: GraphicsQuality) {
        graphicsQuality = quality.rawValue
    }
    
    func getDifficultyValue() -> DifficultyLevel {
        return DifficultyLevel(rawValue: difficulty) ?? .normal
    }
    
    func setDifficulty(_ level: DifficultyLevel) {
        difficulty = level.rawValue
    }
}

enum GraphicsQuality: String, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .low:
            return "Better performance, reduced effects"
        case .medium:
            return "Balanced quality and performance"
        case .high:
            return "Best quality with all effects"
        }
    }
}

enum DifficultyLevel: String, CaseIterable, Identifiable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .easy:
            return "Relaxed pace, perfect for beginners"
        case .normal:
            return "Balanced challenge for most players"
        case .hard:
            return "Intense action for skilled players"
        }
    }
    
    var speedMultiplier: Double {
        switch self {
        case .easy: return 0.7
        case .normal: return 1.0
        case .hard: return 1.5
        }
    }
}
