//
//  MiSnapSampleAppSwiftUIApp.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import SwiftUI

@main
struct MiSnapSampleSwiftUIApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var showLaunchScreen = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                RootTabView()
                    .overlay {
                        GeometryReader { geo in
                            TargetBadge(label: "SwiftUI")
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                                .padding(.trailing, 40)
                                .padding(.bottom, geo.safeAreaInsets.bottom + 24)
                        }
                        .allowsHitTesting(false)
                        .ignoresSafeArea(.keyboard)
                    }
                
                if showLaunchScreen {
                    LaunchScreenView()
                        .transition(.scale.combined(with: .opacity))
                        .zIndex(1)
                }
            }
            .onAppear {
                // Dismiss launch screen after 1.5 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation(.easeOut(duration: 0.4)) {
                        showLaunchScreen = false
                    }
                }
            }
        }
    }
}

private struct TargetBadge: View {
    let label: String
    
    var body: some View {
        Text(label)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundColor(.secondary)
            .background(.background, in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.secondary.opacity(0.35), lineWidth: 0.5)
            )
    }
}
