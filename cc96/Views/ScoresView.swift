//
//  ScoresView.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import SwiftUI

struct ScoresView: View {
    @ObservedObject var scoreService: ScoreService
    @ObservedObject var scoresViewModel: ScoresViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "090F1E"), Color(hex: "1A2339")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header with stats
                VStack(spacing: 15) {
                    HStack(spacing: 12) {
                        MiniStatCard(icon: "trophy.fill", value: "\(scoreService.highScore)", color: .yellow)
                        MiniStatCard(icon: "chart.bar.fill", value: "\(scoreService.scores.count)", color: Color(hex: "01A2FF"))
                        MiniStatCard(icon: "flame.fill", value: "\(scoresViewModel.getUnlockedAchievements().count)/\(scoresViewModel.achievements.count)", color: .orange)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                }
                .padding(.bottom, 20)
                
                // Tab selector
                HStack(spacing: 0) {
                    TabButton(title: "Leaderboard", isSelected: selectedTab == 0) {
                        withAnimation {
                            selectedTab = 0
                        }
                    }
                    
                    TabButton(title: "Statistics", isSelected: selectedTab == 1) {
                        withAnimation {
                            selectedTab = 1
                        }
                    }
                    
                    TabButton(title: "Achievements", isSelected: selectedTab == 2) {
                        withAnimation {
                            selectedTab = 2
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 15)
                
                // Content
                TabView(selection: $selectedTab) {
                    ScoresListView(scoreService: scoreService)
                        .tag(0)
                    
                    StatisticsView(scoreService: scoreService)
                        .tag(1)
                    
                    AchievementsListView(scoresViewModel: scoresViewModel)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            
            // Achievement celebration overlay
            if scoresViewModel.showCelebration, let achievement = scoresViewModel.newlyUnlockedAchievement {
                AchievementCelebrationView(achievement: achievement) {
                    scoresViewModel.showCelebration = false
                }
            }
        }
    }
}

struct MiniStatCard: View {
    let icon: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.08))
        )
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(isSelected ? Color(hex: "01A2FF") : .white.opacity(0.6))
                
                Rectangle()
                    .fill(isSelected ? Color(hex: "01A2FF") : Color.clear)
                    .frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct ScoresListView: View {
    @ObservedObject var scoreService: ScoreService
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if scoreService.scores.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("No scores yet")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("Play a game to start your journey!")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.top, 80)
                } else {
                    ForEach(Array(scoreService.getTopScores(limit: 20).enumerated()), id: \.element.id) { index, score in
                        ScoreRowView(score: score, rank: index + 1)
                            .padding(.horizontal, 20)
                    }
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 30)
        }
    }
}

struct StatisticsView: View {
    @ObservedObject var scoreService: ScoreService
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if scoreService.scores.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "chart.xyaxis.line")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("No statistics yet")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.top, 80)
                } else {
                    // Overview stats
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Overview")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                        
                        VStack(spacing: 12) {
                            StatRow(label: "Total Games", value: "\(scoreService.scores.count)", icon: "gamecontroller.fill")
                            StatRow(label: "Highest Score", value: "\(scoreService.highScore)", icon: "trophy.fill")
                            StatRow(label: "Average Score", value: "\(calculateAverage())", icon: "chart.bar.fill")
                            StatRow(label: "Total Points", value: "\(calculateTotalPoints())", icon: "star.fill")
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.white.opacity(0.05))
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Recent performance
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Recent Performance")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                        
                        PerformanceChart(scores: Array(scoreService.scores.prefix(10)))
                            .frame(height: 150)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.05))
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    // Best games
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Best Games")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                        
                        ForEach(Array(scoreService.getTopScores(limit: 5).enumerated()), id: \.element.id) { index, score in
                            CompactScoreRow(score: score, rank: index + 1)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
            .padding(.top, 20)
        }
    }
    
    private func calculateAverage() -> Int {
        guard !scoreService.scores.isEmpty else { return 0 }
        let total = scoreService.scores.reduce(0) { $0 + $1.value }
        return total / scoreService.scores.count
    }
    
    private func calculateTotalPoints() -> Int {
        scoreService.scores.reduce(0) { $0 + $1.value }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Color(hex: "01A2FF"))
                .frame(width: 30)
            
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "01A2FF"))
        }
    }
}

struct PerformanceChart: View {
    let scores: [Score]
    
    var body: some View {
        GeometryReader { geometry in
            let maxScore = scores.map { $0.value }.max() ?? 1
            let points = scores.enumerated().map { index, score in
                CGPoint(
                    x: CGFloat(index) / CGFloat(max(scores.count - 1, 1)) * geometry.size.width,
                    y: geometry.size.height - (CGFloat(score.value) / CGFloat(maxScore) * geometry.size.height)
                )
            }
            
            ZStack {
                // Grid lines
                Path { path in
                    for i in 0..<5 {
                        let y = geometry.size.height * CGFloat(i) / 4
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                    }
                }
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                
                // Line chart
                Path { path in
                    guard !points.isEmpty else { return }
                    path.move(to: points[0])
                    for point in points.dropFirst() {
                        path.addLine(to: point)
                    }
                }
                .stroke(Color(hex: "01A2FF"), lineWidth: 2)
                
                // Points
                ForEach(points.indices, id: \.self) { index in
                    Circle()
                        .fill(Color(hex: "01A2FF"))
                        .frame(width: 6, height: 6)
                        .position(points[index])
                }
            }
        }
    }
}

struct CompactScoreRow: View {
    let score: Score
    let rank: Int
    
    var body: some View {
        HStack {
            Text("#\(rank)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(getRankColor())
                .frame(width: 40, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(score.value)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Text(score.formattedDate)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            if rank == 1 {
                Image(systemName: "crown.fill")
                    .foregroundColor(.yellow)
                    .font(.system(size: 20))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(rank <= 3 ? 0.08 : 0.03))
        )
    }
    
    private func getRankColor() -> Color {
        switch rank {
        case 1: return Color(hex: "FFD700")
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return .white.opacity(0.6)
        }
    }
}

struct ScoreRowView: View {
    let score: Score
    let rank: Int
    @State private var isExpanded = false
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.spring()) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 15) {
                    // Rank
                    Text("#\(rank)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(rank <= 3 ? Color(hex: "01A2FF") : .white.opacity(0.6))
                        .frame(width: 50, alignment: .leading)
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("\(score.value)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            Label(score.formattedDate, systemImage: "calendar")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                            
                            Label(score.formattedDuration, systemImage: "clock")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    
                    Spacer()
                    
                    // Medal for top 3
                    if rank <= 3 {
                        Image(systemName: "medal.fill")
                            .font(.system(size: 28))
                            .foregroundColor(getMedalColor(rank: rank))
                    }
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding()
            }
            .buttonStyle(PlainButtonStyle())
            
            if isExpanded {
                VStack(spacing: 10) {
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack(spacing: 20) {
                        DetailBadge(icon: "star.fill", value: "\(score.powerUpsUsed)", label: "Power-Ups")
                        DetailBadge(icon: "shield.fill", value: "\(score.obstaclesAvoided)", label: "Dodged")
                        DetailBadge(icon: "clock.fill", value: score.formattedDuration, label: "Time")
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(isExpanded ? 0.08 : 0.05))
        )
    }
    
    private func getMedalColor(rank: Int) -> Color {
        switch rank {
        case 1: return Color(hex: "FFD700")
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return .white
        }
    }
}

struct DetailBadge: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "01A2FF"))
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.05))
        )
    }
}

struct AchievementsListView: View {
    @ObservedObject var scoresViewModel: ScoresViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Progress overview
                let totalAchievements = scoresViewModel.achievements.count
                let unlockedCount = scoresViewModel.getUnlockedAchievements().count
                let progress = Double(unlockedCount) / Double(totalAchievements)
                
                VStack(spacing: 15) {
                    HStack {
                        Text("Progress")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(unlockedCount)/\(totalAchievements)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "01A2FF"))
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 20)
                            
                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "01A2FF"), Color.blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * progress, height: 20)
                        }
                    }
                    .frame(height: 20)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.white.opacity(0.05))
                )
                .padding(.horizontal, 20)
                
                // Unlocked achievements
                let unlockedAchievements = scoresViewModel.getUnlockedAchievements()
                if !unlockedAchievements.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Unlocked (\(unlockedAchievements.count))")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                        
                        ForEach(unlockedAchievements) { achievement in
                            AchievementRowView(achievement: achievement)
                                .padding(.horizontal, 20)
                        }
                    }
                }
                
                // Locked achievements
                let lockedAchievements = scoresViewModel.getLockedAchievements()
                if !lockedAchievements.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Locked (\(lockedAchievements.count))")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        
                        ForEach(lockedAchievements) { achievement in
                            AchievementRowView(achievement: achievement)
                                .padding(.horizontal, 20)
                        }
                    }
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 30)
        }
    }
}

struct AchievementRowView: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color(hex: "01A2FF").opacity(0.2) : Color.white.opacity(0.05))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.iconName)
                    .font(.system(size: 25))
                    .foregroundColor(achievement.isUnlocked ? Color(hex: "01A2FF") : .white.opacity(0.3))
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(achievement.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(achievement.isUnlocked ? .white : .white.opacity(0.5))
                
                Text(achievement.description)
                    .font(.system(size: 14))
                    .foregroundColor(achievement.isUnlocked ? .white.opacity(0.7) : .white.opacity(0.4))
                
                if achievement.isUnlocked, let date = achievement.unlockedAt {
                    Text(formatDate(date))
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "01A2FF"))
                }
            }
            
            Spacer()
            
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 25))
                    .foregroundColor(.green)
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.3))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(achievement.isUnlocked ? Color.white.opacity(0.08) : Color.white.opacity(0.03))
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return "Unlocked: \(formatter.string(from: date))"
    }
}

struct AchievementCelebrationView: View {
    let achievement: Achievement
    let onDismiss: () -> Void
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
            
            VStack(spacing: 30) {
                Text("🎉")
                    .font(.system(size: 80))
                
                Text("Achievement Unlocked!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color(hex: "01A2FF"))
                
                VStack(spacing: 15) {
                    Image(systemName: achievement.iconName)
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "01A2FF"))
                    
                    Text(achievement.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(achievement.description)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(30)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.1))
                        .shadow(color: Color(hex: "01A2FF").opacity(0.5), radius: 20)
                )
                
                Button(action: onDismiss) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: 200)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(hex: "01A2FF"))
                        )
                }
            }
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
}

#Preview {
    ScoresView(scoreService: ScoreService(), scoresViewModel: ScoresViewModel(scoreService: ScoreService()))
}
