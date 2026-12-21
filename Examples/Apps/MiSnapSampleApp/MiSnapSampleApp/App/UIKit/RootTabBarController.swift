//
//  RootTabBarController.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import UIKit

final class RootTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = makeTabs()
        // Docs, Face, DI, Workflow are in the bar; Voice/NFC land in More.
        selectedIndex = 2 // DI
        addTargetBadge()
    }

    private func makeTabs() -> [UIViewController] {
        let documents = DocumentsViewController()
        let face = FaceViewController()
        let digitalIdentity = DigitalIdentityViewController()
        let workflow = WorkflowViewController()
        let voice = VoiceViewController()
        let nfc = NFCViewController()

        return [
            makeNavigationController(root: documents, title: "Docs", icon: "person.text.rectangle"),
            makeNavigationController(root: face, title: "Face", icon: "faceid"),
            // Digital Identity launcher needs a nav stack for embed demos.
            makeNavigationController(root: digitalIdentity, title: "DI", icon: "person.badge.shield.checkmark"),
            makeNavigationController(root: workflow, title: "Workflow", icon: "checklist"),
            makeNavigationController(root: voice, title: "Voice", icon: "waveform"),
            makeNavigationController(root: nfc, title: "NFC", icon: "dot.radiowaves.left.and.right")
        ]
    }

    private func makeNavigationController(root: UIViewController, title: String, icon: String) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        nav.navigationBar.prefersLargeTitles = true
        nav.navigationBar.tintColor = .label

        let standardAppearance = UINavigationBarAppearance()
        standardAppearance.configureWithTransparentBackground()
        standardAppearance.backgroundColor = .clear
        standardAppearance.titleTextAttributes = [.foregroundColor: UIColor.label]
        standardAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.label]

        nav.navigationBar.standardAppearance = standardAppearance
        nav.navigationBar.compactAppearance = standardAppearance
        nav.navigationBar.scrollEdgeAppearance = standardAppearance
        nav.navigationBar.compactScrollEdgeAppearance = standardAppearance

        nav.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: icon), selectedImage: UIImage(systemName: icon))
        return nav
    }
    
    private func addTargetBadge() {
        let badgeContainer = UIView()
        badgeContainer.backgroundColor = .systemBackground
        badgeContainer.layer.cornerRadius = 10
        badgeContainer.layer.masksToBounds = true
        badgeContainer.layer.borderWidth = 0.5
        badgeContainer.layer.borderColor = UIColor.secondaryLabel.withAlphaComponent(0.35).cgColor
        badgeContainer.isUserInteractionEnabled = false
        
        let badgeLabel = UILabel()
        badgeLabel.text = "UIKit"
        let baseCaption = UIFont.preferredFont(forTextStyle: .caption2)
        badgeLabel.font = UIFont.systemFont(ofSize: baseCaption.pointSize, weight: .semibold)
        badgeLabel.textColor = .secondaryLabel
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        badgeContainer.addSubview(badgeLabel)
        badgeContainer.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            badgeLabel.topAnchor.constraint(equalTo: badgeContainer.topAnchor, constant: 2),
            badgeLabel.bottomAnchor.constraint(equalTo: badgeContainer.bottomAnchor, constant: -2),
            badgeLabel.leadingAnchor.constraint(equalTo: badgeContainer.leadingAnchor, constant: 8),
            badgeLabel.trailingAnchor.constraint(equalTo: badgeContainer.trailingAnchor, constant: -8)
        ])
        
        view.addSubview(badgeContainer)
        
        // iPadOS 18+ floating tab bar: `tabBar` is not in `view`, so anchoring to it crashes.
        if tabBar.isDescendant(of: view) {
            NSLayoutConstraint.activate([
                badgeContainer.trailingAnchor.constraint(equalTo: tabBar.trailingAnchor, constant: -40),
                badgeContainer.bottomAnchor.constraint(equalTo: tabBar.topAnchor, constant: -6)
            ])
        } else {
            NSLayoutConstraint.activate([
                badgeContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
                badgeContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -6)
            ])
        }
    }
}
