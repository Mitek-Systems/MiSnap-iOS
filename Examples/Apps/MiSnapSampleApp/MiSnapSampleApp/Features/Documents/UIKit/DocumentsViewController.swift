//
//  DocumentsViewController.swift
//  MiSnapSampleApp
//
//  Copyright © 2026 Mitek Systems Inc. All rights reserved.
//

import UIKit
import Combine
import MiSnap
import MiSnapUX

final class DocumentsViewController: UIViewController {
    private let viewModel = DocumentsViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var activeCaptureController: MiSnapViewController?
    private weak var controlsHeaderView: DocumentsControlsHeaderView?

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .systemBackground
        collectionView.contentInsetAdjustmentBehavior = .automatic
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PresetCardCell.self, forCellWithReuseIdentifier: PresetCardCell.reuseIdentifier)
        collectionView.register(
            DocumentsControlsHeaderView.self,
            forSupplementaryViewOfKind: DocumentsControlsHeaderView.elementKind,
            withReuseIdentifier: DocumentsControlsHeaderView.reuseIdentifier
        )
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Documents"
        navigationItem.largeTitleDisplayMode = .always
        view.backgroundColor = .systemBackground
        setupLayout()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        OrientationManager.shared.setOrientation(.all)
    }

    private func setupLayout() {
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.$shouldShowCapture
            .receive(on: DispatchQueue.main)
            .sink { [weak self] shouldShowCapture in
                guard let self, shouldShowCapture, let preset = self.viewModel.selectedPreset else { return }
                self.presentCapture(for: preset)
            }
            .store(in: &cancellables)

        viewModel.$captureResult
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                guard let self, let result else { return }
                let response = result.mibiString ?? "Failed to extract MIBI data."
                let controller = ResultViewController(
                    response: response,
                    image: result.image
                )
                let nav = UINavigationController(rootViewController: controller)
                nav.modalPresentationStyle = .pageSheet
                self.present(nav, animated: true)
            }
            .store(in: &cancellables)

        viewModel.$alert
            .receive(on: DispatchQueue.main)
            .sink { [weak self] alert in
                guard let self, let alert else { return }
                self.presentAlert(from: alert)
            }
            .store(in: &cancellables)

        viewModel.$aiBasedRtsEnabled
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isEnabled in
                guard let self else { return }
                self.controlsHeaderView?.configure(
                    isAiBasedRtsEnabled: isEnabled,
                    payloadSize: self.viewModel.aiBasedRtsPayloadSize
                )
            }
            .store(in: &cancellables)

        viewModel.$aiBasedRtsPayloadSize
            .receive(on: DispatchQueue.main)
            .sink { [weak self] payloadSize in
                guard let self else { return }
                self.controlsHeaderView?.configure(
                    isAiBasedRtsEnabled: self.viewModel.aiBasedRtsEnabled,
                    payloadSize: payloadSize
                )
            }
            .store(in: &cancellables)
    }

    private func presentCapture(for preset: DocumentPreset) {
        let configuration = viewModel.makeConfiguration(for: preset)
        let controller = MiSnapViewController(with: configuration, delegate: self)
        controller.modalPresentationStyle = .fullScreen
        activeCaptureController = controller
        present(controller, animated: true)
    }

    private func makeLayout() -> UICollectionViewLayout {
        let spacing: CGFloat = 16
        let sectionInset: CGFloat = 16
        let minimumItemWidth: CGFloat = 160

        return UICollectionViewCompositionalLayout { _, environment in
            let availableWidth = environment.container.effectiveContentSize.width - (sectionInset * 2)
            let columns = max(2, Int((availableWidth + spacing) / (minimumItemWidth + spacing)))

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(130)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)

            let groupHeight = NSCollectionLayoutDimension.estimated(130)
            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: groupHeight)
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: columns)
            group.interItemSpacing = .fixed(spacing)

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = spacing
            section.contentInsets = NSDirectionalEdgeInsets(
                top: sectionInset,
                leading: sectionInset,
                bottom: sectionInset,
                trailing: sectionInset
            )

            let headerSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(96)
            )
            let header = NSCollectionLayoutBoundarySupplementaryItem(
                layoutSize: headerSize,
                elementKind: DocumentsControlsHeaderView.elementKind,
                alignment: .top
            )
            header.contentInsets = NSDirectionalEdgeInsets(top: sectionInset, leading: sectionInset, bottom: sectionInset, trailing: sectionInset)
            section.boundarySupplementaryItems = [header]

            return section
        }
    }
}

extension DocumentsViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.availablePresets.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PresetCardCell.reuseIdentifier,
            for: indexPath
        ) as? PresetCardCell else {
            return UICollectionViewCell()
        }

        let preset = viewModel.availablePresets[indexPath.item]
        cell.configure(symbolName: preset.symbolName, title: preset.rawValue)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard
            kind == DocumentsControlsHeaderView.elementKind,
            let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: DocumentsControlsHeaderView.reuseIdentifier,
                for: indexPath
            ) as? DocumentsControlsHeaderView
        else {
            return UICollectionReusableView()
        }

        header.configure(
            isAiBasedRtsEnabled: viewModel.aiBasedRtsEnabled,
            payloadSize: viewModel.aiBasedRtsPayloadSize
        )
        header.onAiBasedRtsChanged = { [weak self] isEnabled in
            self?.viewModel.aiBasedRtsEnabled = isEnabled
        }
        header.onPayloadSizeChanged = { [weak self] payloadSize in
            self?.viewModel.aiBasedRtsPayloadSize = payloadSize
        }
        controlsHeaderView = header
        return header
    }
}

extension DocumentsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let preset = viewModel.availablePresets[indexPath.item]
        viewModel.selectPreset(preset)
    }
}

extension DocumentsViewController: MiSnapViewControllerDelegate {
    func miSnapLicenseStatus(_ status: MiSnapLicenseStatus) {
        viewModel.handleLicenseStatus(status)
    }

    func miSnapSuccess(_ result: MiSnapResult) {
        viewModel.handleSuccessfulCapture(result)
    }

    func miSnapCancelled(_ result: MiSnapResult) {
        viewModel.handleCancellation(result)
    }

    func miSnapException(_ exception: NSException) {
        viewModel.handleException(exception)
    }

    func miSnapShouldBeDismissed() {
        viewModel.handleDismiss()
        activeCaptureController?.dismiss(animated: true) { [weak self] in
            self?.viewModel.handleCaptureCoverDismissed()
            self?.activeCaptureController = nil
        }
    }

    func miSnapCustomTutorial(
        _ documentType: MiSnapScienceDocumentType,
        tutorialMode: MiSnapUxTutorialMode,
        mode: MiSnapMode,
        statuses: [NSNumber]?,
        image: UIImage?
    ) {
        guard let preset = viewModel.selectedPreset else { return }
        let handler = viewModel.handleCustomTutorial(for: preset)
        handler?(documentType, tutorialMode, mode, statuses, image, activeCaptureController)
    }
}

// MARK: - Controls Header

private final class DocumentsControlsHeaderView: UICollectionReusableView {
    static let reuseIdentifier = "DocumentsControlsHeaderView"
    static let elementKind = "DocumentsControlsHeaderViewKind"

    var onAiBasedRtsChanged: ((Bool) -> Void)?
    var onPayloadSizeChanged: ((DocumentAiBasedRtsPayloadSize) -> Void)?

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let toggleSwitch = UISwitch()

    private let payloadIconView = UIImageView()
    private let payloadTitleLabel = UILabel()
    private let payloadMenuButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(isAiBasedRtsEnabled: Bool, payloadSize: DocumentAiBasedRtsPayloadSize = .sdkDefault) {
        toggleSwitch.setOn(isAiBasedRtsEnabled, animated: false)
        payloadMenuButton.setTitle(payloadSize.title, for: .normal)
        payloadMenuButton.menu = makePayloadMenu(current: payloadSize)
        payloadMenuButton.isEnabled = isAiBasedRtsEnabled
    }

    private func setupViews() {
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.image = UIImage(systemName: "sparkles")
        iconView.tintColor = .label
        iconView.preferredSymbolConfiguration = .init(pointSize: 18, weight: .semibold)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "AI-based RTS"
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label

        toggleSwitch.translatesAutoresizingMaskIntoConstraints = false
        toggleSwitch.addTarget(self, action: #selector(toggleChanged), for: .valueChanged)

        payloadIconView.translatesAutoresizingMaskIntoConstraints = false
        payloadIconView.image = UIImage(systemName: "arrow.down.doc")
        payloadIconView.tintColor = .label
        payloadIconView.preferredSymbolConfiguration = .init(pointSize: 18, weight: .semibold)

        payloadTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        payloadTitleLabel.text = "Payload Size"
        payloadTitleLabel.font = .preferredFont(forTextStyle: .headline)
        payloadTitleLabel.textColor = .label

        payloadMenuButton.translatesAutoresizingMaskIntoConstraints = false
        payloadMenuButton.setTitle(DocumentAiBasedRtsPayloadSize.sdkDefault.title, for: .normal)
        payloadMenuButton.semanticContentAttribute = .forceRightToLeft
        payloadMenuButton.showsMenuAsPrimaryAction = true
        payloadMenuButton.changesSelectionAsPrimaryAction = false
        payloadMenuButton.menu = makePayloadMenu(current: .sdkDefault)

        addSubview(iconView)
        addSubview(titleLabel)
        addSubview(toggleSwitch)
        addSubview(payloadIconView)
        addSubview(payloadTitleLabel)
        addSubview(payloadMenuButton)
    }

    private func setupLayout() {
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: leadingAnchor),
            iconView.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),

            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 8),
            titleLabel.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),

            toggleSwitch.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 12),
            toggleSwitch.trailingAnchor.constraint(equalTo: trailingAnchor),
            toggleSwitch.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),

            payloadIconView.leadingAnchor.constraint(equalTo: leadingAnchor),
            payloadIconView.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 16),
            payloadIconView.widthAnchor.constraint(equalToConstant: 20),
            payloadIconView.heightAnchor.constraint(equalToConstant: 20),
            payloadIconView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),

            payloadTitleLabel.leadingAnchor.constraint(equalTo: payloadIconView.trailingAnchor, constant: 8),
            payloadTitleLabel.centerYAnchor.constraint(equalTo: payloadIconView.centerYAnchor),

            payloadMenuButton.leadingAnchor.constraint(greaterThanOrEqualTo: payloadTitleLabel.trailingAnchor, constant: 12),
            payloadMenuButton.trailingAnchor.constraint(equalTo: trailingAnchor),
            payloadMenuButton.centerYAnchor.constraint(equalTo: payloadIconView.centerYAnchor)
        ])
    }

    @objc private func toggleChanged(_ sender: UISwitch) {
        onAiBasedRtsChanged?(sender.isOn)
    }

    private func makePayloadMenu(current: DocumentAiBasedRtsPayloadSize) -> UIMenu {
        UIMenu(title: "", options: .displayInline, children: DocumentAiBasedRtsPayloadSize.allCases.map { size in
            UIAction(title: size.title, state: current == size ? .on : .off) { [weak self] _ in
                self?.onPayloadSizeChanged?(size)
            }
        })
    }
}
