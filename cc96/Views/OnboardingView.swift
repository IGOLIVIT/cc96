//
//  OnboardingView.swift
//  CircuitArcade
//
//  Created by IGOR on 17/11/2025.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "090F1E"), Color(hex: "1A2339")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == viewModel.currentPage ? Color(hex: "01A2FF") : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut, value: viewModel.currentPage)
                    }
                }
                .padding(.top, 50)
                
                Spacer()
                
                // Page content
                TabView(selection: $viewModel.currentPage) {
                    ForEach(Array(viewModel.pages.enumerated()), id: \.element.id) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: viewModel.currentPage)
                
                Spacer()
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if viewModel.currentPage > 0 {
                        Button(action: {
                            viewModel.previousPage()
                        }) {
                            Text("Back")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "01A2FF"))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(Color(hex: "01A2FF"), lineWidth: 2)
                                )
                        }
                    }
                    
                    Button(action: {
                        if viewModel.currentPage < viewModel.pages.count - 1 {
                            viewModel.nextPage()
                        } else {
                            viewModel.completeOnboarding()
                            dismiss()
                        }
                    }) {
                        Text(viewModel.currentPage < viewModel.pages.count - 1 ? "Next" : "Get Started")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color(hex: "01A2FF"))
                                    .shadow(color: Color(hex: "01A2FF").opacity(0.5), radius: 10, x: 0, y: 5)
                            )
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [page.accentColor.opacity(0.3), page.accentColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 150, height: 150)
                    .shadow(color: page.accentColor.opacity(0.5), radius: 20, x: 0, y: 10)
                
                Image(systemName: page.iconName)
                    .font(.system(size: 60))
                    .foregroundColor(page.accentColor)
            }
            .padding(.top, 40)
            
            // Title
            Text(page.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Description
            Text(page.description)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(5)
        }
    }
}

#Preview {
    OnboardingView()
}

