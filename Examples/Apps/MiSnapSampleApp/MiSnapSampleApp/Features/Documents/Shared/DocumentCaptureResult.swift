//
//  DocumentCaptureResult.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import Foundation
import MiSnap

// MARK: - Identifiable MiSnap Result Wrapper
struct DocumentCaptureResult: Identifiable {
    let id: UUID
    let result: MiSnapResult

    var mibiString: String? {
        var components: [String] = []

        if let aiBasedRts = result.aiBasedRts, let payload = Data(base64Encoded: aiBasedRts) {
            let formattedSize = ByteCountFormatter.string(fromByteCount: Int64(payload.count), countStyle: .file)
            components.append("AI-based RTS payload size: \(formattedSize)")
        }

        if let mibi = result.mibi.string {
            components.append(mibi)
        }

        return components.isEmpty ? nil : components.joined(separator: "\n\n")
    }
    
    var image: UIImage? {
        result.image
    }
    
    init(_ result: MiSnapResult) {
        self.id = UUID()
        self.result = result
    }
}
