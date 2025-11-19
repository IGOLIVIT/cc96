//
//  SettingsView.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    @State private var showResetAlert = false
    @AppStorage("playerName") private var playerName = "Player"
    @State private var editingName = false
    @State private var tempName = ""
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "090F1E"), Color(hex: "1A2339")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Profile section
                    VStack(spacing: 15) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Color(hex: "01A2FF"))
                        
                        if editingName {
                            HStack {
                                TextField("Player Name", text: $tempName)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(maxWidth: 200)
                                
                                Button("Save") {
                                    if !tempName.isEmpty {
                                        playerName = tempName
                                    }
                                    editingName = false
                                }
                                .foregroundColor(Color(hex: "01A2FF"))
                            }
                        } else {
                            HStack {
                                Text(playerName)
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Button(action: {
                                    tempName = playerName
                                    editingName = true
                                }) {
                                    Image(systemName: "pencil.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                }
                            }
                        }
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 10)
                    
                    // Game Settings
                    SettingsSection(title: "Game") {
                        VStack(spacing: 10) {
                            // Difficulty
                            VStack(alignment: .leading, spacing: 15) {
                                HStack {
                                    Image(systemName: "gauge")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                        .frame(width: 40)
                                    
                                    Text("Difficulty")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                }
                                
                                Picker("Difficulty", selection: Binding(
                                    get: { settingsViewModel.getDifficultyValue() },
                                    set: { settingsViewModel.setDifficulty($0) }
                                )) {
                                    ForEach(DifficultyLevel.allCases) { difficulty in
                                        Text(difficulty.rawValue).tag(difficulty)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .colorMultiply(Color(hex: "01A2FF"))
                                
                                Text(settingsViewModel.getDifficultyValue().description)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                                    .padding(.leading, 40)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.05))
                            )
                            
                            SettingsToggle(
                                title: "Auto-Pause",
                                icon: "pause.circle.fill",
                                isOn: $settingsViewModel.autoPause
                            )
                            
                            SettingsToggle(
                                title: "Power-Up Hints",
                                icon: "lightbulb.fill",
                                isOn: $settingsViewModel.showPowerUpHints
                            )
                            
                            SettingsToggle(
                                title: "Combo Counter",
                                icon: "flame.fill",
                                isOn: $settingsViewModel.showComboCounter
                            )
                        }
                    }
                    
                    // Audio settings
                    SettingsSection(title: "Audio") {
                        VStack(spacing: 10) {
                            SettingsToggle(
                                title: "Sound Effects",
                                icon: "speaker.wave.2.fill",
                                isOn: $settingsViewModel.soundEnabled
                            )
                            
                            SettingsToggle(
                                title: "Background Music",
                                icon: "music.note",
                                isOn: $settingsViewModel.musicEnabled
                            )
                            
                            // Volume control
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "speaker.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                        .frame(width: 40)
                                    
                                    Text("Volume")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(Int(settingsViewModel.volumeLevel * 100))%")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                }
                                
                                Slider(value: $settingsViewModel.volumeLevel, in: 0...1)
                                    .accentColor(Color(hex: "01A2FF"))
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.05))
                            )
                        }
                    }
                    
                    // Controls
                    SettingsSection(title: "Controls") {
                        VStack(spacing: 10) {
                            SettingsToggle(
                                title: "Haptic Feedback",
                                icon: "hand.tap.fill",
                                isOn: $settingsViewModel.hapticEnabled
                            )
                            
                            SettingsToggle(
                                title: "Vibrate on Collision",
                                icon: "iphone.radiowaves.left.and.right",
                                isOn: $settingsViewModel.vibrateOnCollision
                            )
                            
                            // Sensitivity
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "hand.point.up.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                        .frame(width: 40)
                                    
                                    Text("Touch Sensitivity")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text(getSensitivityLabel())
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                }
                                
                                Slider(value: $settingsViewModel.touchSensitivity, in: 0.5...2.0)
                                    .accentColor(Color(hex: "01A2FF"))
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.05))
                            )
                        }
                    }
                    
                    // Visual settings
                    SettingsSection(title: "Visual") {
                        VStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 15) {
                                HStack {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "01A2FF"))
                                        .frame(width: 40)
                                    
                                    Text("Graphics Quality")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                }
                                
                                Picker("Graphics Quality", selection: Binding(
                                    get: { settingsViewModel.getGraphicsQualityValue() },
                                    set: { settingsViewModel.setGraphicsQuality($0) }
                                )) {
                                    ForEach(GraphicsQuality.allCases) { quality in
                                        Text(quality.rawValue).tag(quality)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .colorMultiply(Color(hex: "01A2FF"))
                                
                                Text(settingsViewModel.getGraphicsQualityValue().description)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                                    .padding(.leading, 40)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.05))
                            )
                            
                            SettingsToggle(
                                title: "Particle Effects",
                                icon: "sparkles",
                                isOn: $settingsViewModel.particleEffects
                            )
                            
                            SettingsToggle(
                                title: "Screen Shake",
                                icon: "camera.aperture",
                                isOn: $settingsViewModel.screenShake
                            )
                            
                            SettingsToggle(
                                title: "Show FPS Counter",
                                icon: "gauge.with.dots.needle.67percent",
                                isOn: $settingsViewModel.showFPS
                            )
                        }
                    }
                    
                    // Accessibility
                    SettingsSection(title: "Accessibility") {
                        VStack(spacing: 10) {
                            SettingsToggle(
                                title: "Reduce Motion",
                                icon: "figure.walk.motion",
                                isOn: $settingsViewModel.reduceMotion
                            )
                            
                            SettingsToggle(
                                title: "High Contrast",
                                icon: "circle.lefthalf.filled",
                                isOn: $settingsViewModel.highContrast
                            )
                            
                            SettingsToggle(
                                title: "Colorblind Mode",
                                icon: "eye.fill",
                                isOn: $settingsViewModel.colorblindMode
                            )
                        }
                    }
                    
                    // Data Management
                    SettingsSection(title: "Data") {
                        VStack(spacing: 10) {
                            Button(action: {
                                showResetAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "trash.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.red)
                                        .frame(width: 40)
                                    
                                    Text("Reset All Data")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.red)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.red.opacity(0.5))
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(Color.red.opacity(0.08))
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .alert("Reset All Data", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                settingsViewModel.resetAllData()
            }
        } message: {
            Text("This will permanently delete all your scores, achievements, and progress. This action cannot be undone.")
        }
    }
    
    private func getSensitivityLabel() -> String {
        let value = settingsViewModel.touchSensitivity
        if value < 1.0 {
            return "Low"
        } else if value < 1.5 {
            return "Normal"
        } else {
            return "High"
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .padding(.leading, 5)
            
            VStack(spacing: 10) {
                content
            }
        }
    }
}

struct SettingsToggle: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "01A2FF"))
                .frame(width: 40)
            
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "01A2FF")))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.05))
        )
    }
}

#Preview {
    SettingsView(
        settingsViewModel: SettingsViewModel(
            scoreService: ScoreService(),
            scoresViewModel: ScoresViewModel(scoreService: ScoreService())
        )
    )
}
