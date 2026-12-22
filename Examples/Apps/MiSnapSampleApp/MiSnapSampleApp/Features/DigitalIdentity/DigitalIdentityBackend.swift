//
//  DigitalIdentityBackend.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import Foundation

/// Stand-in for your backend. The sample returns bundled fixtures so the demos run without a server.
///
/// Replace each method with a call to your own backend, which calls the Mitek Digital Identity API.
/// Never put API credentials in the app.
struct DigitalIdentityBackend {
    enum BackendError: LocalizedError {
        case fixtureMissing(String)

        var errorDescription: String? {
            switch self {
            case .fixtureMissing(let name): return "Could not load \(name).json from the app bundle."
            }
        }
    }

    /// Replace with your backend's ListProviders call. Pass the response to `MiSnapDigitalIdentitySession(providers:)`.
    func providers() async throws -> Data {
        try fixture(named: "providers_valid")
    }

    /// Replace with your backend's Start call: forward `payload` and return the verification session JSON.
    func start(payload: Data) async throws -> Data {
        try fixture(named: "validVerificationSessionRedirectFlow")
    }

    /// Replace with polling your backend until the verification session is completed. Throw if it fails or expires.
    func waitUntilCompleted(sessionId: String) async throws {
        try await Task.sleep(nanoseconds: 1_200_000_000)
    }

    private func fixture(named name: String) throws -> Data {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            throw BackendError.fixtureMissing(name)
        }
        return data
    }
}
