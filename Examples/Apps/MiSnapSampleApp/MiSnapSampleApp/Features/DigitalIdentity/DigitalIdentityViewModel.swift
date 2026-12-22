//
//  DigitalIdentityViewModel.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import Foundation
import Combine
import UIKit
import MiSnapDigitalIdentity
import MiSnapDigitalIdentityUX

/// How the sample Digital Identity tab launches Digital Identity UX for integrators to compare.
enum DigitalIdentityDemoKind: String, CaseIterable, Identifiable {
    /// `session.makeModalViewController()` as a page sheet; the SDK owns the modal, nav chrome, and Close.
    case modalSelfContained
    /// `session.makeModalViewController(style: .fullScreen)`; the SDK owns the modal, nav chrome, and Close.
    case fullScreenSelfContained
    /// Pushed host shell with `session.makeEmbeddedViewController()`: the host owns the bar and removal.
    case embeddedInHost

    var id: String { rawValue }

    var title: String {
        switch self {
        case .modalSelfContained: return "Modal"
        case .fullScreenSelfContained: return "Full Screen Modal"
        case .embeddedInHost: return "Embedded"
        }
    }

    /// Host navigation title when this kind is pushed into a sample shell.
    var hostNavigationTitle: String { "Verify identity" }
}

extension MiSnapDigitalIdentityProvidersSearchStyle {
    static let sampleOptions: [Self] = [.automatic, .inline, .hidden]

    var sampleTitle: String {
        switch self {
        case .automatic: return "Automatic"
        case .inline: return "Inline"
        case .hidden: return "Hidden"
        @unknown default: return "Unknown"
        }
    }
}

/// Sample theme presets, applied when Custom Appearance is on.
enum DigitalIdentitySampleTheme: String, CaseIterable, Identifiable {
    /// Demonstrates adaptive light/dark brand colors + non-default fonts.
    case custom
    /// Soft sky → lavender canvas gradient.
    case gradient

    var id: String { rawValue }

    var title: String {
        switch self {
        case .custom: return "Custom"
        case .gradient: return "Gradient"
        }
    }

    /// Visibly non-system: indigo/amber brand, darker surfaces, serif titles.
    /// Each token is adaptive so light and dark both stay readable.
    static func applyCustom(to theme: MiSnapDigitalIdentityTheme) {
        theme.accent = Self.dynamic(
            light: UIColor(red: 0.35, green: 0.20, blue: 0.85, alpha: 1),
            dark: UIColor(red: 1.00, green: 0.62, blue: 0.20, alpha: 1)
        )
        theme.background = .color(Self.dynamic(
            light: UIColor(red: 0.93, green: 0.91, blue: 0.97, alpha: 1),
            dark: UIColor(red: 0.09, green: 0.08, blue: 0.14, alpha: 1)
        ))
        theme.surface = Self.dynamic(
            light: UIColor(red: 0.99, green: 0.98, blue: 1.00, alpha: 1),
            dark: UIColor(red: 0.16, green: 0.15, blue: 0.22, alpha: 1)
        )
        theme.primaryText = Self.dynamic(
            light: UIColor(red: 0.14, green: 0.10, blue: 0.28, alpha: 1),
            dark: UIColor(red: 0.96, green: 0.95, blue: 0.98, alpha: 1)
        )
        theme.secondaryText = Self.dynamic(
            light: UIColor(red: 0.40, green: 0.34, blue: 0.55, alpha: 1),
            dark: UIColor(red: 0.72, green: 0.70, blue: 0.82, alpha: 1)
        )
        theme.error = Self.dynamic(
            light: UIColor(red: 0.72, green: 0.12, blue: 0.28, alpha: 1),
            dark: UIColor(red: 1.00, green: 0.45, blue: 0.55, alpha: 1)
        )
        theme.titleFont = Self.systemFont(size: 22, weight: .bold, design: .serif)
        theme.bodyFont = Self.systemFont(size: 16, weight: .medium, design: .rounded)
    }

    /// Demonstrates a gradient `background` with soft sky → lavender stops and matching card surfaces.
    static func applyGradient(to theme: MiSnapDigitalIdentityTheme) {
        theme.accent = Self.dynamic(
            light: UIColor(red: 0.12, green: 0.42, blue: 0.72, alpha: 1),
            dark: UIColor(red: 0.45, green: 0.78, blue: 0.95, alpha: 1)
        )
        theme.surface = Self.dynamic(
            light: UIColor(red: 0.98, green: 0.99, blue: 1.00, alpha: 1),
            dark: UIColor(red: 0.14, green: 0.18, blue: 0.28, alpha: 1)
        )
        theme.primaryText = Self.dynamic(
            light: UIColor(red: 0.10, green: 0.16, blue: 0.28, alpha: 1),
            dark: UIColor(red: 0.93, green: 0.95, blue: 0.98, alpha: 1)
        )
        theme.secondaryText = Self.dynamic(
            light: UIColor(red: 0.32, green: 0.40, blue: 0.52, alpha: 1),
            dark: UIColor(red: 0.68, green: 0.74, blue: 0.84, alpha: 1)
        )
        theme.error = Self.dynamic(
            light: UIColor(red: 0.72, green: 0.16, blue: 0.22, alpha: 1),
            dark: UIColor(red: 1.00, green: 0.48, blue: 0.52, alpha: 1)
        )
        theme.background = .gradient(MiSnapDigitalIdentityBackgroundGradient(
            colors: [
                Self.dynamic(
                    light: UIColor(red: 0.78, green: 0.90, blue: 0.98, alpha: 1),
                    dark: UIColor(red: 0.06, green: 0.14, blue: 0.28, alpha: 1)
                ),
                Self.dynamic(
                    light: UIColor(red: 0.88, green: 0.84, blue: 0.97, alpha: 1),
                    dark: UIColor(red: 0.12, green: 0.10, blue: 0.28, alpha: 1)
                )
            ]
        ))
    }

    /// Host / session shell fill matching SDK page canvas (gradient first stop or grouped).
    static func canvasUIColor(from theme: MiSnapDigitalIdentityTheme) -> UIColor {
        switch theme.background {
        case .gradient(let gradient) where gradient.colors.count >= 2: return gradient.colors[0]
        case .color(let color): return color
        default: return .systemGroupedBackground
        }
    }

    /// Production-style adaptive token: resolve light/dark from the trait collection.
    private static func dynamic(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        }
    }

    private static func systemFont(
        size: CGFloat,
        weight: UIFont.Weight,
        design: UIFontDescriptor.SystemDesign
    ) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(design) else { return base }
        return UIFont(descriptor: descriptor, size: size)
    }
}

/// Sample picker label for `providerLogoShape`.
func providerLogoShapeTitle(_ shape: MiSnapDigitalIdentityProviderLogoShape) -> String {
    switch shape {
    case .roundedCorners: return "Rounded Corners"
    case .circle: return "Circle"
    @unknown default: return "Unknown"
    }
}

private enum StubHostError: LocalizedError {
    case emptyPayload

    var errorDescription: String? {
        switch self {
        case .emptyPayload: return "Encrypted payload was empty."
        }
    }
}

@MainActor
final class DigitalIdentityViewModel: ObservableObject {
    @Published var alert: AlertConfig?
    @Published var providersSearchStyle: MiSnapDigitalIdentityProvidersSearchStyle = .automatic
    @Published var recentlyUsedEnabled = true
    @Published var providerLogoShape: MiSnapDigitalIdentityProviderLogoShape = .circle
    /// Off: no `withCustomTheme` call, the out-of-the-box look. On: the options below apply.
    @Published var customAppearance = false
    @Published var sampleTheme: DigitalIdentitySampleTheme = .custom
    @Published var usesLiquidGlass = false

    let fixtureRedirectURI = "misnapsample://digital-identity/callback"
    /// Replace its methods with calls to your backend.
    private let backend = DigitalIdentityBackend()
    /// True while a demo launch fetches the provider list (blocking loader over the screen).
    @Published private(set) var isPreparingLaunch = false
    /// Providers List fetched by `prepareToLaunch`.
    private(set) var providersData: Data?
    /// Why the last `makeSession` returned nil, for hosts that show it inline.
    private(set) var setupError: String?

    func makeConfiguration(kind: DigitalIdentityDemoKind) -> MiSnapDigitalIdentityConfiguration? {
        guard let providersData else {
            return nil
        }
        let searchStyle = providersSearchStyle
        let recentlyUsedEnabled = self.recentlyUsedEnabled
        var configuration = MiSnapDigitalIdentityConfiguration()
            .withCustomUxParameters { parameters in
                parameters.providersSearchStyle = searchStyle
                parameters.maxRecentProviders = recentlyUsedEnabled ? 4 : 0
            }
        guard customAppearance else { return configuration }
        let sampleTheme = self.sampleTheme
        let providerLogoShape = self.providerLogoShape
        let usesLiquidGlass = self.usesLiquidGlass
        configuration = configuration.withCustomTheme { theme in
            switch sampleTheme {
            case .custom:
                DigitalIdentitySampleTheme.applyCustom(to: theme)
            case .gradient:
                DigitalIdentitySampleTheme.applyGradient(to: theme)
            }
            theme.providerLogoShape = providerLogoShape
            if usesLiquidGlass { theme.cardStyle = .glass }
        }
        return configuration
    }

    /// One session per launch. The host closures call `DigitalIdentityBackend`.
    func makeSession(
        configuration: MiSnapDigitalIdentityConfiguration,
        onResult: @escaping MiSnapDigitalIdentitySession.ResultHandler
    ) -> MiSnapDigitalIdentitySession? {
        guard let providersData else {
            setupError = "The Providers List is not loaded."
            alert = AlertConfig(title: "Invalid setup", message: "The Providers List is not loaded.")
            return nil
        }
        do {
            setupError = nil
            return try MiSnapDigitalIdentitySession(
                providers: providersData,
                redirectUri: fixtureRedirectURI,
                configuration: configuration,
                startVerification: { [weak self] request in
                    guard let self else { throw CancellationError() }
                    return try await self.startVerification(request)
                },
                awaitVerification: { [weak self] session in
                    guard let self else { throw CancellationError() }
                    try await self.awaitVerification(session)
                },
                onResult: onResult
            )
        } catch {
            // Bad providers JSON or redirect URI: an integration bug, caught before anything is shown.
            setupError = String(describing: error)
            alert = AlertConfig(title: "Invalid setup", message: String(describing: error))
            return nil
        }
    }

    /// The single result of a session. Every failure ends the session at once, so the host guides the user:
    /// the sample shows an alert. Providers screen endings dismiss first; Status endings are dismissed by the host before this runs.
    func handleResult(_ result: MiSnapDigitalIdentityResult) {
        switch result.outcome {
        case .verificationFinished:
            alert = AlertConfig(
                title: "Verification completed",
                message: "Get the verified data from your backend.\nsessionId: \(result.sessionId ?? "none")"
            )
        case .cancelled(.browserClosed):
            alert = AlertConfig(
                title: "Sign-in cancelled",
                message: "You closed the browser before finishing.\nsessionId: \(result.sessionId ?? "none")"
            )
        case .cancelled:
            break
        case .failed(let failure):
            alert = AlertConfig(
                title: "Verification failed",
                message: "\(Self.reason(for: failure))\nsessionId: \(result.sessionId ?? "none")"
            )
        @unknown default:
            break
        }
    }

    private static func reason(for failure: MiSnapDigitalIdentityOutcome.Failure) -> String {
        switch failure {
        case .hostError(let error):
            return "Your backend closure threw: \(error.localizedDescription)"
        case .startPayload(let error):
            return "Could not build the Start payload: \(String(describing: error))"
        case .verificationSession(let error):
            return "Verification session was rejected: \(String(describing: error))"
        case .handoff(.browserUnavailable(let description)):
            return "The browser could not be opened: \(description)"
        case .handoff(.nativeAppUnavailable(let description)):
            return "The provider app could not be opened (is it installed?): \(description)"
        case .startVerificationTimeout:
            return "Your backend did not return a verification session in time."
        @unknown default:
            return "Unknown failure."
        }
    }

    /// Start: forwards the encrypted payload to the backend, which returns the verification session JSON.
    /// Throwing ends the session with `.failed(.hostError(error))`.
    private func startVerification(_ request: MiSnapDigitalIdentityStartRequest) async throws -> Data {
        guard request.payload.isEmpty == false else {
            throw StubHostError.emptyPayload
        }
        return try await backend.start(payload: request.payload)
    }

    /// Finish polling after the handoff: the SDK keeps Status until this returns.
    private func awaitVerification(_ session: MiSnapDigitalIdentityVerificationSession) async throws {
        try await backend.waitUntilCompleted(sessionId: session.sessionId)
    }

    /// Call before launching any demo: fetches the Providers List while `isPreparingLaunch` shows a loader.
    /// Returns whether the demo can launch; a failed fetch has shown an alert.
    func prepareToLaunch() async -> Bool {
        isPreparingLaunch = true
        defer { isPreparingLaunch = false }
        do {
            providersData = try await backend.providers()
            return true
        } catch {
            providersData = nil
            alert = AlertConfig(title: "Providers List", message: error.localizedDescription)
            return false
        }
    }
}
