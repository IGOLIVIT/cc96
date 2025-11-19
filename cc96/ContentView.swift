//
//  ContentView.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import SwiftUI
import Foundation

struct ContentView: View {
    
    @StateObject private var gameService = GameService()
    @StateObject private var scoreService = ScoreService()
    @StateObject private var scoresViewModel: ScoresViewModel
    @StateObject private var settingsViewModel: SettingsViewModel
    @StateObject private var onboardingViewModel = OnboardingViewModel()
    
    @State private var selectedTab = 0
    @State private var showOnboarding = false
    
    init() {
        let scoreService = ScoreService()
        let scoresViewModel = ScoresViewModel(scoreService: scoreService)
        _scoreService = StateObject(wrappedValue: scoreService)
        _scoresViewModel = StateObject(wrappedValue: scoresViewModel)
        _settingsViewModel = StateObject(wrappedValue: SettingsViewModel(scoreService: scoreService, scoresViewModel: scoresViewModel))
    }
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    
    var body: some View {
        
        NavigationView {
            
            ZStack {
                
                LinearGradient(
                    colors: [Color(hex: "090F1E"), Color(hex: "1A2339")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if isFetched == false {
                    
                    ProgressView()
                    
                } else if isFetched == true {
                    
                    if isBlock == true {
                        
                        VStack(spacing: 0) {
                            // Main content
                            TabView(selection: $selectedTab) {
                                MainMenuView(gameService: gameService, scoreService: scoreService, selectedTab: $selectedTab)
                                    .tag(0)
                                
                                ScoresView(scoreService: scoreService, scoresViewModel: scoresViewModel)
                                    .tag(1)
                                
                                SettingsView(settingsViewModel: settingsViewModel)
                                    .tag(2)
                            }
                            .tabViewStyle(.page(indexDisplayMode: .never))
                            
                            // Custom tab bar
                            CustomTabBar(selectedTab: $selectedTab)
                        }
                        
                    } else if isBlock == false {
                        
                        WebSystem()
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                
                makeServerRequest()
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            if !onboardingViewModel.hasCompletedOnboarding {
                showOnboarding = true
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView()
        }
    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = false
            self.isFetched = true
            return
        }
        
        print("🚀 Making request to: \(url.absoluteString)")
        print("🏠 Host: \(url.host ?? "unknown")")
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Добавляем заголовки для имитации браузера
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("ru-RU,ru;q=0.9,en;q=0.8", forHTTPHeaderField: "Accept-Language")
        request.setValue("gzip, deflate, br", forHTTPHeaderField: "Accept-Encoding")
        
        print("📤 Request Headers: \(request.allHTTPHeaderFields ?? [:])")
        
        // Создаем URLSession без автоматических редиректов
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: RedirectHandler(), delegateQueue: nil)
        
        session.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                // Если есть любая ошибка (включая SSL) - блокируем
                if let error = error {
                    print("❌ Network error: \(error.localizedDescription)")
                    print("Server unavailable, showing block")
                    self.isBlock = true
                    self.isFetched = true
                    return
                }
                
                // Если получили ответ от сервера
                if let httpResponse = response as? HTTPURLResponse {
                    
                    print("📡 HTTP Status Code: \(httpResponse.statusCode)")
                    print("📋 Response Headers: \(httpResponse.allHeaderFields)")
                    
                    // Логируем тело ответа для диагностики
                    if let data = data, let responseBody = String(data: data, encoding: .utf8) {
                        print("📄 Response Body: \(responseBody.prefix(500))") // Первые 500 символов
                    }
                    
                    if httpResponse.statusCode == 200 {
                        // Проверяем, есть ли контент в ответе
                        let contentLength = httpResponse.value(forHTTPHeaderField: "Content-Length") ?? "0"
                        let hasContent = data?.count ?? 0 > 0
                        
                        if contentLength == "0" || !hasContent {
                            // Пустой ответ = "do nothing" от Keitaro
                            print("🚫 Empty response (do nothing): Showing block")
                            self.isBlock = true
                            self.isFetched = true
                        } else {
                            // Есть контент = успех
                            print("✅ Success with content: Showing WebView")
                            self.isBlock = false
                            self.isFetched = true
                        }
                        
                    } else if httpResponse.statusCode >= 300 && httpResponse.statusCode < 400 {
                        // Редиректы = успех (есть оффер)
                        print("✅ Redirect (code \(httpResponse.statusCode)): Showing WebView")
                        self.isBlock = false
                        self.isFetched = true
                        
                    } else {
                        // 404, 403, 500 и т.д. - блокируем
                        print("🚫 Error code \(httpResponse.statusCode): Showing block")
                        self.isBlock = true
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // Нет HTTP ответа - блокируем
                    print("❌ No HTTP response: Showing block")
                    self.isBlock = true
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
}

struct MainMenuView: View {
    @ObservedObject var gameService: GameService
    @ObservedObject var scoreService: ScoreService
    @State private var showGame = false
    @State private var animateLogo = false
    @Binding var selectedTab: Int
    
    var body: some View {
        ZStack {
            VStack(spacing: 30) {
                Spacer()
                
                // Logo
                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 120))
                    .foregroundColor(Color(hex: "01A2FF"))
                    .shadow(color: Color(hex: "01A2FF"), radius: 20)
                    .scaleEffect(animateLogo ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateLogo)
                
                // Stats Grid
                HStack(spacing: 15) {
                    StatCard(
                        icon: "trophy.fill",
                        value: "\(scoreService.highScore)",
                        label: "Best"
                    )
                    
                    StatCard(
                        icon: "gamecontroller.fill",
                        value: "\(scoreService.scores.count)",
                        label: "Games"
                    )
                    
                    StatCard(
                        icon: "star.fill",
                        value: "\(calculateAverage())",
                        label: "Avg"
                    )
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Play button
                NavigationLink(destination: GameView(gameService: gameService, scoreService: scoreService), isActive: $showGame) {
                    Button(action: {
                        showGame = true
                    }) {
                        HStack(spacing: 15) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 28))
                            Text("START GAME")
                                .font(.system(size: 24, weight: .bold))
                                .tracking(2)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "01A2FF"), Color(hex: "01A2FF").opacity(0.7)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: Color(hex: "01A2FF").opacity(0.7), radius: 20, x: 0, y: 10)
                        )
                    }
                }
                .padding(.horizontal, 30)
                
                // Quick actions
                HStack(spacing: 15) {
                    QuickActionButton(icon: "chart.line.uptrend.xyaxis", label: "Stats") {
                        selectedTab = 1
                    }
                    
                    QuickActionButton(icon: "trophy.fill", label: "Scores") {
                        selectedTab = 1
                    }
                    
                    QuickActionButton(icon: "gearshape", label: "Settings") {
                        selectedTab = 2
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 20)
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            animateLogo = true
        }
    }
    
    private func calculateAverage() -> Int {
        guard !scoreService.scores.isEmpty else { return 0 }
        let total = scoreService.scores.reduce(0) { $0 + $1.value }
        return total / scoreService.scores.count
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "01A2FF"))
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.08))
                .shadow(color: Color(hex: "01A2FF").opacity(0.2), radius: 5)
        )
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                
                Text(label)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(.white.opacity(0.8))
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.05))
            )
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(icon: "house.fill", title: "Home", isSelected: selectedTab == 0) {
                selectedTab = 0
            }
            
            TabBarButton(icon: "chart.bar.fill", title: "Scores", isSelected: selectedTab == 1) {
                selectedTab = 1
            }
            
            TabBarButton(icon: "gearshape.fill", title: "Settings", isSelected: selectedTab == 2) {
                selectedTab = 2
            }
        }
        .padding(.vertical, 10)
        .background(
            Rectangle()
                .fill(Color(hex: "1A2339"))
                .shadow(color: .black.opacity(0.3), radius: 10, y: -5)
        )
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? Color(hex: "01A2FF") : .white.opacity(0.5))
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? Color(hex: "01A2FF") : .white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ContentView()
}
