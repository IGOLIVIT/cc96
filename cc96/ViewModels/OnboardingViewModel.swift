//
//  OnboardingViewModel.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import Foundation
import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding = false
    @Published var currentPage = 0
    
    let pages = [
        OnboardingPage(
            title: "Welcome",
            description: "Navigate through electrifying circuits and test your reflexes in this futuristic adventure!",
            iconName: "bolt.circle.fill",
            accentColor: Color(hex: "01A2FF")
        ),
        OnboardingPage(
            title: "Collect Power-Ups",
            description: "Grab Speed Boosts, Shields, and Score Multipliers to enhance your gameplay and survive longer!",
            iconName: "star.circle.fill",
            accentColor: Color(hex: "01A2FF")
        ),
        OnboardingPage(
            title: "Avoid Obstacles",
            description: "Watch out for Circuit Spikes and Roaming Viruses. Use your reflexes to dodge them and reach new high scores!",
            iconName: "exclamationmark.triangle.fill",
            accentColor: Color(hex: "01A2FF")
        )
    ]
    
    func nextPage() {
        if currentPage < pages.count - 1 {
            withAnimation {
                currentPage += 1
            }
        }
    }
    
    func previousPage() {
        if currentPage > 0 {
            withAnimation {
                currentPage -= 1
            }
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
    }
}

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let iconName: String
    let accentColor: Color
}

