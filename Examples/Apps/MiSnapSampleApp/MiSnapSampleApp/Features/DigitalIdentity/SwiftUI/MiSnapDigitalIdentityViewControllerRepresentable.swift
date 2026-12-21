//
//  MiSnapDigitalIdentityViewControllerRepresentable.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import SwiftUI
import MiSnapDigitalIdentityUX

/// Embeds the session's view controller in SwiftUI. The host must pass a stable session; `update` is a no-op.
struct MiSnapDigitalIdentityViewControllerRepresentable: UIViewControllerRepresentable {
    let session: MiSnapDigitalIdentitySession

    func makeUIViewController(context: Context) -> UIViewController {
        session.makeEmbeddedViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
