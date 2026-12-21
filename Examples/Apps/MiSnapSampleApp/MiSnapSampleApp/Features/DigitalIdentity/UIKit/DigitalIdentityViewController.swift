//
//  DigitalIdentityViewController.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import UIKit
import Combine
import MiSnapDigitalIdentity
import MiSnapDigitalIdentityUX

/// Digital Identity tab launcher — presents Digital Identity UX in several host patterns.
final class DigitalIdentityViewController: UIViewController {
    private let viewModel = DigitalIdentityViewModel()
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let demos = DigitalIdentityDemoKind.allCases
    private enum Section: Int, CaseIterable {
        case appearance
        case providers
        case presentations
    }

    private enum AppearanceRow: Int, CaseIterable {
        case customAppearance
        case theme
        case logoShape
        case liquidGlass
    }

    private enum ProvidersRow: Int, CaseIterable {
        case search
        case recentlyUsed
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Digital Identity"
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = .systemGroupedBackground

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        viewModel.$alert
            .receive(on: DispatchQueue.main)
            .sink { [weak self] alert in
                guard let self, let alert else { return }
                self.presentAlert(from: alert)
            }
            .store(in: &cancellables)

        viewModel.$isPreparingLaunch
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isPreparing in
                self?.loadingOverlay.isHidden = !isPreparing
                if isPreparing { self?.loadingSpinner.startAnimating() } else { self?.loadingSpinner.stopAnimating() }
            }
            .store(in: &cancellables)

        installLoadingOverlay()
    }

    private let loadingOverlay = UIView()
    private let loadingSpinner = UIActivityIndicatorView(style: .large)

    /// Blocks taps while a demo launch fetches the provider list.
    private func installLoadingOverlay() {
        loadingOverlay.translatesAutoresizingMaskIntoConstraints = false
        loadingOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        loadingOverlay.isHidden = true
        loadingSpinner.color = .white
        let caption = UILabel()
        caption.text = "Fetching providers…"
        caption.textColor = .white
        caption.font = .preferredFont(forTextStyle: .subheadline)
        let stack = UIStackView(arrangedSubviews: [loadingSpinner, caption])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        loadingOverlay.addSubview(stack)
        view.addSubview(loadingOverlay)
        NSLayoutConstraint.activate([
            loadingOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            loadingOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.centerXAnchor.constraint(equalTo: loadingOverlay.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: loadingOverlay.centerYAnchor)
        ])
    }

    /// Fetches the Providers List behind the loader before launching.
    private func prepareAndLaunch(_ kind: DigitalIdentityDemoKind) {
        Task { [weak self] in
            guard let self, await viewModel.prepareToLaunch() else { return }
            launch(kind)
        }
    }

    private func launch(_ kind: DigitalIdentityDemoKind) {
        switch kind {
        case .modalSelfContained:
            presentSession(kind: kind, style: .pageSheet)
        case .fullScreenSelfContained:
            presentSession(kind: kind, style: .fullScreen)
        case .embeddedInHost:
            let host = DigitalIdentityEmbeddedHostViewController(kind: kind, viewModel: viewModel)
            navigationController?.pushViewController(host, animated: true)
        }
    }

    /// SDK-owned modal. Providers screen endings dismiss themselves. Status stays up until this host dismisses it.
    private func presentSession(kind: DigitalIdentityDemoKind, style: UIModalPresentationStyle) {
        guard let configuration = viewModel.makeConfiguration(kind: kind),
              let session = viewModel.makeSession(
                configuration: configuration,
                onResult: { [weak self] result in
                    guard let self else { return }
                    if self.presentedViewController != nil {
                        self.dismiss(animated: true) {
                            self.viewModel.handleResult(result)
                        }
                    } else {
                        self.viewModel.handleResult(result)
                    }
                }
              ) else {
            return
        }
        present(session.makeModalViewController(style: style), animated: true)
    }
}

extension DigitalIdentityViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch Section(rawValue: section) {
        case .appearance: return "Appearance"
        case .providers: return "Providers"
        case .presentations: return "Start Verification"
        case .none: return nil
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section) {
        case .appearance: return viewModel.customAppearance ? AppearanceRow.allCases.count : 1
        case .providers: return ProvidersRow.allCases.count
        case .presentations: return demos.count
        case .none: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        var config = cell.defaultContentConfiguration()
        cell.accessoryView = nil
        cell.selectionStyle = .none
        switch Section(rawValue: indexPath.section) {
        case .appearance:
            switch AppearanceRow(rawValue: indexPath.row) {
            case .customAppearance:
                config.text = "Custom Appearance"
                cell.accessoryView = toggleSwitch(
                    isOn: viewModel.customAppearance
                ) { [weak self] isOn in
                    guard let self else { return }
                    viewModel.customAppearance = isOn
                    tableView.reloadSections([Section.appearance.rawValue], with: .automatic)
                }
            case .theme:
                config.text = "Theme"
                cell.accessoryView = popUpButton(
                    options: DigitalIdentitySampleTheme.allCases,
                    selected: viewModel.sampleTheme,
                    optionTitle: \.title,
                    indexPath: indexPath
                ) { [weak self] in self?.viewModel.sampleTheme = $0 }
            case .logoShape:
                config.text = "Logo Shape"
                cell.accessoryView = popUpButton(
                    options: [
                        MiSnapDigitalIdentityProviderLogoShape.circle,
                        .roundedCorners
                    ],
                    selected: viewModel.providerLogoShape,
                    optionTitle: providerLogoShapeTitle,
                    indexPath: indexPath
                ) { [weak self] in self?.viewModel.providerLogoShape = $0 }
            case .liquidGlass:
                config.text = "Liquid Glass"
                cell.accessoryView = toggleSwitch(
                    isOn: viewModel.usesLiquidGlass
                ) { [weak self] in self?.viewModel.usesLiquidGlass = $0 }
            case .none:
                break
            }
        case .providers:
            switch ProvidersRow(rawValue: indexPath.row) {
            case .search:
                config.text = "Search"
                cell.accessoryView = popUpButton(
                    options: MiSnapDigitalIdentityProvidersSearchStyle.sampleOptions,
                    selected: viewModel.providersSearchStyle,
                    optionTitle: \.sampleTitle,
                    indexPath: indexPath
                ) { [weak self] in self?.viewModel.providersSearchStyle = $0 }
            case .recentlyUsed:
                config.text = "Recently Used"
                cell.accessoryView = toggleSwitch(
                    isOn: viewModel.recentlyUsedEnabled
                ) { [weak self] in self?.viewModel.recentlyUsedEnabled = $0 }
            case .none:
                break
            }
        case .presentations:
            config.text = demos[indexPath.row].title
            config.textProperties.color = .tintColor
            config.textProperties.font = UIFontMetrics(forTextStyle: .body)
                .scaledFont(for: .systemFont(ofSize: 17, weight: .semibold))
            cell.selectionStyle = .default
        case .none:
            break
        }
        cell.contentConfiguration = config
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Section(rawValue: indexPath.section) == .presentations else { return }
        prepareAndLaunch(demos[indexPath.row])
    }

    private func toggleSwitch(isOn: Bool, onChange: @escaping (Bool) -> Void) -> UISwitch {
        let control = UISwitch()
        control.isOn = isOn
        control.addAction(UIAction { action in
            guard let toggle = action.sender as? UISwitch else { return }
            onChange(toggle.isOn)
        }, for: .valueChanged)
        return control
    }

    private func popUpButton<Option: Equatable>(
        options: [Option],
        selected: Option,
        optionTitle: (Option) -> String,
        indexPath: IndexPath,
        onSelect: @escaping (Option) -> Void
    ) -> UIButton {
        let actions = options.map { option in
            UIAction(title: optionTitle(option), state: option == selected ? .on : .off) { [weak self] _ in
                onSelect(option)
                // Reload so the accessory button is re-sized to the new title.
                self?.tableView.reloadRows(at: [indexPath], with: .none)
            }
        }
        let button = UIButton(configuration: .plain())
        button.menu = UIMenu(children: actions)
        button.showsMenuAsPrimaryAction = true
        button.changesSelectionAsPrimaryAction = true
        button.sizeToFit()
        return button
    }
}
// MARK: - Embedded host shell

private final class DigitalIdentityEmbeddedHostViewController: UIViewController {
    private let kind: DigitalIdentityDemoKind
    private let viewModel: DigitalIdentityViewModel
    private var session: MiSnapDigitalIdentitySession?

    init(kind: DigitalIdentityDemoKind, viewModel: DigitalIdentityViewModel) {
        self.kind = kind
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = kind.hostNavigationTitle
        navigationItem.largeTitleDisplayMode = .never
        applyFrostedNavigationBarAppearance()
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )

        guard let configuration = viewModel.makeConfiguration(kind: kind),
              let session = viewModel.makeSession(
                configuration: configuration,
                onResult: { [weak self] result in
                    self?.viewModel.handleResult(result)
                    self?.navigationController?.popViewController(animated: true)
                }
              ) else {
            view.backgroundColor = .systemGroupedBackground
            return
        }
        view.backgroundColor = DigitalIdentitySampleTheme.canvasUIColor(from: configuration.theme)
        self.session = session

        // Host owns chrome and removal; embed the session VC full-bleed (SDK never pops itself).
        let controller = session.makeEmbeddedViewController()
        addChild(controller)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: view.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            controller.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        controller.didMove(toParent: self)
    }

    @objc private func cancelTapped() {
        // The host owns removal: ask the session to end (it reports `.cancelled(.hostCancelled)`), and the
        // result handler pops this screen.
        session?.cancel()
    }

    /// Keep the bar clear so SDK inline-search `.material` can frost continuously under the host chrome.
    private func applyFrostedNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: UIColor.label]
        navigationItem.standardAppearance = appearance
        navigationItem.compactAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactScrollEdgeAppearance = appearance
    }
}
