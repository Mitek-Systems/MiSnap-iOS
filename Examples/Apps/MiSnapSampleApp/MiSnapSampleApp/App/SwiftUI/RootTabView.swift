//
//  RootTabView.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import SwiftUI

// MARK: - Root View
struct RootTabView: View {
    var body: some View {
#if swift(>=5.10)
        if #available(iOS 18, *) {
            ModernTabs()
        } else {
            LegacyTabs()
        }
#else
        LegacyTabs()
#endif
    }
}

// MARK: - Tab Configuration
// Order matters: first four stay in the tab bar; Voice/NFC fall into More.
private enum AppTab: Int, CaseIterable {
    case documents
    case face
    case digitalIdentity
    case workflow
    case voice
    case nfc
    
    var title: String {
        switch self {
        case .documents: return "Docs"
        case .face: return "Face"
        case .digitalIdentity: return "DI"
        case .workflow: return "Workflow"
        case .voice: return "Voice"
        case .nfc: return "NFC"
        }
    }
    
    var icon: String {
        switch self {
        case .documents: return "person.text.rectangle"
        case .face: return "faceid"
        case .digitalIdentity: return "person.badge.shield.checkmark"
        case .workflow: return "checklist"
        case .voice: return "waveform"
        case .nfc: return "dot.radiowaves.left.and.right"
        }
    }
    
    @MainActor
    @ViewBuilder
    var destination: some View {
        switch self {
        case .documents: DocumentsView(viewModel: DocumentsViewModel())
        case .face: FaceView(viewModel: FaceViewModel())
        case .digitalIdentity: DigitalIdentityView(viewModel: DigitalIdentityViewModel())
        case .workflow: WorkflowView(viewModel: WorkflowViewModel())
        case .voice: VoiceView(viewModel: VoiceViewModel())
        case .nfc: NFCView(viewModel: NFCViewModel())
        }
    }
}

#if swift(>=5.10)
// MARK: - Modern Implementation (iOS 18+)
@available(iOS 18, *)
private struct ModernTabs: View {
    @State private var selectedTab: AppTab = .digitalIdentity
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Tab(tab.title, systemImage: tab.icon, value: tab) {
                    tab.destination
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
    }
}
#endif

// MARK: - Legacy Implementation (iOS 16-17)
private struct LegacyTabs: View {
    @State private var selectedTab: AppTab = .digitalIdentity
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                tab.destination
                    .tabItem {
                        Label(tab.title, systemImage: tab.icon)
                    }
                    .tag(tab)
            }
        }
    }
}

// MARK: - Previews
#Preview("Main Tabs — Light") {
    RootTabView()
}

#Preview("Main Tabs — Dark") {
    RootTabView()
        .preferredColorScheme(.dark)
}
