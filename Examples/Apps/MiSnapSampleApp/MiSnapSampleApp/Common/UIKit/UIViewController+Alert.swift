//
//  UIViewController+Alert.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import UIKit

extension UIViewController {
    func presentAlert(from config: AlertConfig, onDismiss: (() -> Void)? = nil) {
        let usesAttributed = config.monospacedMessage || !config.images.isEmpty
        let alertController = UIAlertController(
            title: config.title,
            message: usesAttributed ? nil : config.message,
            preferredStyle: .alert
        )
        if usesAttributed {
            alertController.setValue(attributedAlertMessage(from: config), forKey: "attributedMessage")
        }

        let dismiss = { onDismiss?() }
        switch (config.primaryButton, config.secondaryButton) {
        case let (.some(primary), .some(secondary)):
            alertController.addAction(UIAlertAction(title: primary.title, style: .default) { _ in
                primary.action()
                dismiss()
            })
            alertController.addAction(UIAlertAction(title: secondary.title, style: .cancel) { _ in
                secondary.action()
                dismiss()
            })
        case let (.some(primary), .none):
            alertController.addAction(UIAlertAction(title: primary.title, style: .default) { _ in
                primary.action()
                dismiss()
            })
        default:
            alertController.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                dismiss()
            })
        }

        present(alertController, animated: true)
    }

    private func attributedAlertMessage(from config: AlertConfig) -> NSAttributedString {
        let bodyFont: [NSAttributedString.Key: Any] = config.monospacedMessage
            ? [.font: UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)]
            : [.font: UIFont.preferredFont(forTextStyle: .footnote)]
        let result = NSMutableAttributedString(string: config.message, attributes: bodyFont)
        if !config.images.isEmpty {
            let centered = NSMutableParagraphStyle()
            centered.alignment = .center
            centered.paragraphSpacingBefore = 10
            result.append(NSAttributedString(string: "\n\n", attributes: bodyFont))
            for image in config.images {
                let attachment = NSTextAttachment()
                attachment.image = image
                let maxWidth: CGFloat = 120
                let scale = min(1, maxWidth / max(image.size.width, 1))
                attachment.bounds = CGRect(
                    origin: .zero,
                    size: CGSize(width: image.size.width * scale, height: image.size.height * scale)
                )
                let block = NSMutableAttributedString(attachment: attachment)
                block.addAttribute(.paragraphStyle, value: centered, range: NSRange(location: 0, length: block.length))
                result.append(block)
            }
        }
        return result
    }
}
