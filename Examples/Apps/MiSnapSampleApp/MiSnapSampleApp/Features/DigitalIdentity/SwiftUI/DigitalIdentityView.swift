//
//  DigitalIdentityView.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import SwiftUI
import UIKit
import MiSnapDigitalIdentityUX

struct DigitalIdentityView: View {
    @StateObject var viewModel: DigitalIdentityViewModel
    @State private var launchSession: MiSnapDigitalIdentitySession?
    @State private var launchStyle: UIModalPresentationStyle = .pageSheet
    @State private var isDigitalIdentityPresented = false
    @State private var pushEmbeddedInHost = false
    @State private var pushEmbeddedKind: DigitalIdentityDemoKind?

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Appearance")) {
                    Toggle("Custom Appearance", isOn: $viewModel.customAppearance.animation())

                    if viewModel.customAppearance {
                        Picker("Theme", selection: $viewModel.sampleTheme) {
                            ForEach(DigitalIdentitySampleTheme.allCases) { theme in
                                Text(theme.title).tag(theme)
                            }
                        }
                        .pickerStyle(.menu)

                        Picker("Logo Shape", selection: $viewModel.providerLogoShape) {
                            ForEach(
                                [MiSnapDigitalIdentityProviderLogoShape.circle, .roundedCorners],
                                id: \.self
                            ) { shape in
                                Text(providerLogoShapeTitle(shape)).tag(shape)
                            }
                        }
                        .pickerStyle(.menu)

                        Toggle("Liquid Glass", isOn: $viewModel.usesLiquidGlass)
                    }
                }

                Section(header: Text("Providers")) {
                    Picker("Search", selection: $viewModel.providersSearchStyle) {
                        ForEach(MiSnapDigitalIdentityProvidersSearchStyle.sampleOptions, id: \.self) { option in
                            Text(option.sampleTitle).tag(option)
                        }
                    }
                    .pickerStyle(.menu)

                    Toggle("Recently Used", isOn: $viewModel.recentlyUsedEnabled)
                }

                Section(header: Text("Start Verification")) {
                    ForEach(DigitalIdentityDemoKind.allCases) { kind in
                        demoRow(kind)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationBarTitle(Text("Digital Identity"), displayMode: .large)
            .background(
                NavigationLink(
                    destination: DigitalIdentityEmbeddedHostView(
                        kind: pushEmbeddedKind ?? .embeddedInHost,
                        viewModel: viewModel
                    ),
                    isActive: $pushEmbeddedInHost
                ) {
                    EmptyView()
                }
                .hidden()
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .overlay {
            if viewModel.isPreparingLaunch {
                ZStack {
                    Color.black.opacity(0.25).ignoresSafeArea()
                    ProgressView("Fetching providers…")
                        .padding(24)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
        .background(DigitalIdentityAlertHost(alert: $viewModel.alert))
        .miSnapDigitalIdentity(
            isPresented: $isDigitalIdentityPresented,
            session: launchSession,
            style: launchStyle
        )
    }

    /// SDK-owned modal through the SwiftUI modifier: the session is created per launch from the current settings.
    private func launchModal(kind: DigitalIdentityDemoKind, style: UIModalPresentationStyle) {
        guard let configuration = viewModel.makeConfiguration(kind: kind),
              let session = viewModel.makeSession(
                configuration: configuration,
                onResult: { [weak viewModel] result in viewModel?.handleResult(result) }
              ) else {
            return
        }
        launchSession = session
        launchStyle = style
        isDigitalIdentityPresented = true
    }

    private func demoRow(_ kind: DigitalIdentityDemoKind) -> some View {
        Button {
            Task {
                // Fetches the Providers List behind a loader first.
                guard await viewModel.prepareToLaunch() else { return }
                switch kind {
                case .modalSelfContained:
                    launchModal(kind: kind, style: .pageSheet)
                case .fullScreenSelfContained:
                    launchModal(kind: kind, style: .fullScreen)
                case .embeddedInHost:
                    pushEmbeddedKind = kind
                    pushEmbeddedInHost = true
                }
            }
        } label: {
            Text(kind.title)
                .font(.body.weight(.semibold))
                .foregroundColor(.accentColor)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Host-owned bar + embedded UX

private struct DigitalIdentityEmbeddedHostView: View {
    let kind: DigitalIdentityDemoKind
    @ObservedObject var viewModel: DigitalIdentityViewModel
    @Environment(\.presentationMode) private var presentationMode
    /// Handled once the pop finishes: an alert shown during the pop transition is lost.
    @State private var pendingResult: MiSnapDigitalIdentityResult?

    var body: some View {
        DigitalIdentitySessionContainer(
            kind: kind,
            viewModel: viewModel,
            onFinished: { result in
                pendingResult = result
                presentationMode.wrappedValue.dismiss()
            }
        )
        .onDisappear {
            guard let result = pendingResult else { return }
            pendingResult = nil
            viewModel.handleResult(result)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .navigationBarTitle(
            Text(kind.hostNavigationTitle),
            displayMode: .inline
        )
        .navigationBarItems(
            trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            }
        )
        .modifier(DigitalIdentityEmbeddedHostToolbarModifier())
    }
}

/// Clear host bar so providers inline-search material can extend underneath as one frost band.
private struct DigitalIdentityEmbeddedHostToolbarModifier: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.toolbarBackground(.hidden, for: .navigationBar)
        } else {
            content
        }
    }
}

// MARK: - Shared session host

private struct DigitalIdentitySessionContainer: View {
    let kind: DigitalIdentityDemoKind
    @ObservedObject var viewModel: DigitalIdentityViewModel
    /// Called with the session result; the host removes this screen and handles the result.
    let onFinished: (MiSnapDigitalIdentityResult) -> Void
    @State private var session: MiSnapDigitalIdentitySession?
    @State private var createFailed = false

    var body: some View {
        Group {
            if let session {
                MiSnapDigitalIdentityViewControllerRepresentable(session: session)
            } else if createFailed {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    Text("Could not start Digital Identity")
                        .font(.title2.bold())
                    Text(viewModel.setupError ?? "Unknown error.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                ProgressView()
            }
        }
        .onAppear {
            guard session == nil, !createFailed else { return }
            guard let configuration = viewModel.makeConfiguration(kind: kind),
                  let created = viewModel.makeSession(
                    configuration: configuration,
                    onResult: { result in onFinished(result) }
                  ) else {
                createFailed = true
                return
            }
            session = created
        }
    }
}

/// SwiftUI `Alert` ignores message fonts; UIAlertController can use a monospaced attributed message.
private struct DigitalIdentityAlertHost: UIViewControllerRepresentable {
    @Binding var alert: AlertConfig?

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.backgroundColor = .clear
        controller.view.isUserInteractionEnabled = false
        return controller
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        guard let alert, controller.presentedViewController == nil else { return }
        let id = alert.id
        controller.presentAlert(from: alert) {
            if self.alert?.id == id {
                self.alert = nil
            }
        }
    }
}

#Preview("Digital Identity") {
    DigitalIdentityView(viewModel: DigitalIdentityViewModel())
}
