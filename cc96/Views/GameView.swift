//
//  GameView.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import SwiftUI
import Combine

struct GameView: View {
    @StateObject private var viewModel: GameViewModel
    @ObservedObject var gameService: GameService
    @Environment(\.dismiss) var dismiss
    @State private var comboMultiplier: Int = 1
    @State private var showComboText = false
    @State private var showLevelUp = false
    @State private var previousLevel = 1
    
    init(gameService: GameService, scoreService: ScoreService) {
        self.gameService = gameService
        _viewModel = StateObject(wrappedValue: GameViewModel(gameService: gameService, scoreService: scoreService))
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color(hex: "090F1E"), Color(hex: "1A2339")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // Circuit pattern background
                CircuitPatternView()
                    .opacity(0.1)
                
                // Game objects
                ForEach(viewModel.gameObjects) { object in
                    GameObjectView(object: object)
                        .position(
                            x: object.position.x * geometry.size.width,
                            y: object.position.y * geometry.size.height
                        )
                }
                
                // Player
                PlayerView(hasShield: gameService.hasActiveShield())
                    .position(
                        x: gameService.playerPosition.x * geometry.size.width,
                        y: gameService.playerPosition.y * geometry.size.height
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let newPosition = CGPoint(
                                    x: value.location.x / geometry.size.width,
                                    y: value.location.y / geometry.size.height
                                )
                                gameService.movePlayer(to: newPosition)
                            }
                    )
                
                // Combo indicator
                if showComboText && comboMultiplier > 1 {
                    VStack {
                        Spacer()
                        Text("COMBO x\(comboMultiplier)")
                            .font(.system(size: 48, weight: .black))
                            .foregroundColor(Color(hex: "01A2FF"))
                            .shadow(color: Color(hex: "01A2FF"), radius: 20)
                            .scaleEffect(showComboText ? 1.2 : 0.8)
                            .animation(.spring(response: 0.3), value: showComboText)
                        Spacer()
                            .frame(height: 200)
                    }
                }
                
                // Level up indicator
                if showLevelUp {
                    VStack {
                        Spacer()
                        VStack(spacing: 15) {
                            Text("LEVEL UP!")
                                .font(.system(size: 42, weight: .black))
                                .foregroundColor(.white)
                                .shadow(color: Color(hex: gameService.getLevelConfig().color), radius: 20)
                            
                            HStack(spacing: 10) {
                                Text("LVL \(gameService.currentLevel)")
                                    .font(.system(size: 32, weight: .black))
                                    .foregroundColor(Color(hex: gameService.getLevelConfig().color))
                                
                                Text(gameService.getLevelConfig().name.uppercased())
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.black.opacity(0.7))
                            )
                        }
                        .scaleEffect(showLevelUp ? 1.0 : 0.5)
                        .opacity(showLevelUp ? 1.0 : 0.0)
                        .animation(.spring(response: 0.5), value: showLevelUp)
                        Spacer()
                    }
                }
                
                // HUD
                VStack {
                    HStack(alignment: .top) {
                        // Score and level panel
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 8) {
                                Text("LVL \(gameService.currentLevel)")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(Color(hex: gameService.getLevelConfig().color))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color(hex: gameService.getLevelConfig().color).opacity(0.2))
                                    )
                                
                                Text(gameService.getLevelConfig().name.uppercased())
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Text("SCORE")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.6))
                            Text("\(gameService.score)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Color(hex: "01A2FF"))
                            
                            // Combo
                            if comboMultiplier > 1 {
                                HStack(spacing: 3) {
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.orange)
                                    Text("x\(comboMultiplier)")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.black.opacity(0.5))
                        )
                        
                        Spacer()
                        
                        VStack(spacing: 8) {
                            // Pause button
                            Button(action: {
                                viewModel.pauseGame()
                            }) {
                                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(
                                        Circle()
                                            .fill(Color.black.opacity(0.5))
                                    )
                            }
                            
                            // Speed indicator
                            VStack(spacing: 2) {
                                Image(systemName: "speedometer")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                                Text(String(format: "%.1fx", gameService.gameSpeed))
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            .padding(6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.5))
                            )
                        }
                    }
                    .padding()
                    
                    // Active power-ups
                    if !gameService.activePowerUps.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(Array(gameService.activePowerUps.keys), id: \.self) { powerUp in
                                    PowerUpIndicatorView(powerUp: powerUp)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer()
                }
                
                // Pause overlay
                if viewModel.isPaused {
                    PauseOverlay(
                        score: gameService.score,
                        onResume: { viewModel.pauseGame() },
                        onRestart: { viewModel.restartGame() },
                        onQuit: {
                            viewModel.endGame()
                            dismiss()
                        }
                    )
                }
                
                // Game over overlay
                if viewModel.showGameOver {
                    GameOverOverlay(
                        score: gameService.score,
                        highScore: viewModel.scoreService.highScore,
                        onRestart: { viewModel.restartGame() },
                        onQuit: { dismiss() }
                    )
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.startGame()
            previousLevel = gameService.currentLevel
        }
        .onReceive(Just(gameService.score)) { newValue in
            if newValue > 0 {
                updateCombo(newValue: newValue)
                checkLevelUp()
            }
        }
    }
    
    private func updateCombo(newValue: Int) {
        if newValue > 0 && newValue % 100 == 0 {
            comboMultiplier = min(comboMultiplier + 1, 10)
            showComboText = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                showComboText = false
            }
        }
    }
    
    private func checkLevelUp() {
        if gameService.currentLevel > previousLevel {
            previousLevel = gameService.currentLevel
            showLevelUp = true
            HapticService.shared.achievementUnlocked()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                showLevelUp = false
            }
        }
    }
}

struct CircuitPatternView: View {
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let rows = 20
                let cols = 10
                let cellWidth = geometry.size.width / CGFloat(cols)
                let cellHeight = geometry.size.height / CGFloat(rows)
                
                for row in 0..<rows {
                    for col in 0..<cols {
                        let x = CGFloat(col) * cellWidth
                        let y = CGFloat(row) * cellHeight
                        
                        // Draw random circuit patterns
                        if Bool.random() {
                            path.move(to: CGPoint(x: x, y: y))
                            path.addLine(to: CGPoint(x: x + cellWidth, y: y))
                        }
                        if Bool.random() {
                            path.move(to: CGPoint(x: x, y: y))
                            path.addLine(to: CGPoint(x: x, y: y + cellHeight))
                        }
                    }
                }
            }
            .stroke(Color(hex: "01A2FF"), lineWidth: 1)
        }
    }
}

struct PlayerView: View {
    let hasShield: Bool
    @State private var pulseAnimation = false
    
    var body: some View {
        ZStack {
            if hasShield {
                Circle()
                    .stroke(Color.blue, lineWidth: 3)
                    .frame(width: 60, height: 60)
                    .blur(radius: 2)
                    .opacity(0.8)
                    .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulseAnimation)
            }
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "01A2FF"), Color(hex: "01A2FF").opacity(0.5)],
                        center: .center,
                        startRadius: 5,
                        endRadius: 20
                    )
                )
                .frame(width: 40, height: 40)
                .shadow(color: Color(hex: "01A2FF"), radius: 10)
        }
        .onAppear {
            pulseAnimation = true
        }
    }
}

struct GameObjectView: View {
    let object: GameObject
    @State private var rotation: Double = 0
    
    var body: some View {
        Group {
            switch object.type {
            case .obstacle(let obstacleType):
                ZStack {
                    Image(systemName: obstacleType.iconName)
                        .font(.system(size: 30 * (object.size?.scale ?? 1.0)))
                        .foregroundColor(getObstacleColor(obstacleType))
                        .shadow(color: getObstacleColor(obstacleType), radius: 5)
                        .rotationEffect(.degrees(rotation))
                    
                    // Size indicator for large obstacles
                    if let size = object.size, size == .huge || size == .large {
                        Circle()
                            .stroke(getObstacleColor(obstacleType).opacity(0.3), lineWidth: 2)
                            .frame(width: 50 * size.scale, height: 50 * size.scale)
                    }
                }
                
            case .powerUp(let powerUpType):
                Image(systemName: powerUpType.iconName)
                    .font(.system(size: 25))
                    .foregroundColor(getPowerUpColor(powerUpType))
                    .shadow(color: getPowerUpColor(powerUpType), radius: 5)
                    .rotationEffect(.degrees(rotation))
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
    
    private func getObstacleColor(_ type: ObstacleType) -> Color {
        switch type {
        case .circuitSpike: return .red
        case .roamingVirus: return Color(hex: "FF6B6B")
        case .electricWall: return Color(hex: "FF4444")
        case .dataCorruption: return Color(hex: "FF0000")
        }
    }
    
    private func getPowerUpColor(_ type: PowerUpType) -> Color {
        switch type {
        case .speedBoost: return .yellow
        case .shield: return .blue
        case .scoreMultiplier: return .purple
        case .slowMotion: return .cyan
        }
    }
}

struct PowerUpIndicatorView: View {
    let powerUp: PowerUpType
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: powerUp.iconName)
                .font(.system(size: 14))
                .foregroundColor(getColor(powerUp))
            
            Text(powerUp.rawValue)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(getColor(powerUp), lineWidth: 1)
                )
        )
    }
    
    private func getColor(_ type: PowerUpType) -> Color {
        switch type {
        case .speedBoost: return .yellow
        case .shield: return .blue
        case .scoreMultiplier: return .purple
        case .slowMotion: return .cyan
        }
    }
}

struct PauseOverlay: View {
    let score: Int
    let onResume: () -> Void
    let onRestart: () -> Void
    let onQuit: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(hex: "01A2FF"))
                
                Text("PAUSED")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(.white)
                
                // Current score
                VStack(spacing: 5) {
                    Text("Current Score")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    Text("\(score)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Color(hex: "01A2FF"))
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.08))
                )
                
                VStack(spacing: 12) {
                    Button(action: onResume) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Resume")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: 250)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(hex: "01A2FF"))
                                .shadow(color: Color(hex: "01A2FF").opacity(0.5), radius: 10)
                        )
                    }
                    
                    Button(action: onRestart) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Restart")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "01A2FF"))
                        .frame(maxWidth: 250)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color(hex: "01A2FF"), lineWidth: 2)
                        )
                    }
                    
                    Button(action: onQuit) {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("Main Menu")
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                        .frame(maxWidth: 250)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                    }
                }
            }
        }
    }
}

struct GameOverOverlay: View {
    let score: Int
    let highScore: Int
    let onRestart: () -> Void
    let onQuit: () -> Void
    @State private var showNewRecord = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.92)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                if score >= highScore && score > 0 {
                    Text("🎉 NEW RECORD! 🎉")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.yellow)
                        .scaleEffect(showNewRecord ? 1.1 : 0.9)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: showNewRecord)
                }
                
                Text("GAME OVER")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(spacing: 15) {
                    // Final Score
                    VStack(spacing: 5) {
                        Text("Final Score")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("\(score)")
                            .font(.system(size: 56, weight: .bold))
                            .foregroundColor(Color(hex: "01A2FF"))
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.white.opacity(0.08))
                    )
                    
                    // High Score
                    if highScore > 0 {
                        HStack {
                            Image(systemName: "trophy.fill")
                                .foregroundColor(.yellow)
                            Text("Best: \(highScore)")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.05))
                        )
                    }
                }
                .padding(.horizontal, 30)
                
                VStack(spacing: 12) {
                    Button(action: onRestart) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Play Again")
                        }
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: 250)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(hex: "01A2FF"))
                                .shadow(color: Color(hex: "01A2FF").opacity(0.5), radius: 10)
                        )
                    }
                    
                    Button(action: onQuit) {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("Main Menu")
                        }
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "01A2FF"))
                        .frame(maxWidth: 250)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color(hex: "01A2FF"), lineWidth: 2)
                        )
                    }
                }
            }
        }
        .onAppear {
            showNewRecord = true
        }
    }
}

#Preview {
    GameView(gameService: GameService(), scoreService: ScoreService())
}
