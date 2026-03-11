//
//  ChecklistViewController.swift
//  TravelPal
//  Created by Pat Chang
//

import UIKit

class ChecklistViewController: UIViewController {

    private let viewModel = ChecklistViewModel()
    private var tableView: UITableView!
    private var headerView: UIView!
    private var progressRingLayer: CAShapeLayer!
    private var progressBackgroundLayer: CAShapeLayer!
    private var percentageLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
        setupNavigationBar()
        view.tintColor = .systemGreen
        navigationController?.navigationBar.tintColor = .systemGreen
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let gradientLayer = view.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = view.bounds
        }
        let progressSize: CGFloat = 100
        progressBackgroundLayer?.position = CGPoint(x: view.bounds.width / 2 - progressSize / 2, y: 20)
        progressRingLayer?.position = CGPoint(x: view.bounds.width / 2 - progressSize / 2, y: 20)
    }

    private func setupUI() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor.systemGreen.withAlphaComponent(0.1).cgColor,
            UIColor.systemBackground.cgColor
        ]
        gradientLayer.locations = [0.0, 0.3]
        view.layer.insertSublayer(gradientLayer, at: 0)

        headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = .clear
        view.addSubview(headerView)

        let progressSize: CGFloat = 100
        let circularPath = UIBezierPath(
            arcCenter: CGPoint(x: progressSize / 2, y: progressSize / 2),
            radius: progressSize / 2,
            startAngle: -CGFloat.pi / 2,
            endAngle: 3 * CGFloat.pi / 2,
            clockwise: true
        )
        progressBackgroundLayer = CAShapeLayer()
        progressBackgroundLayer.path = circularPath.cgPath
        progressBackgroundLayer.strokeColor = UIColor.systemGray5.cgColor
        progressBackgroundLayer.lineWidth = 10
        progressBackgroundLayer.fillColor = UIColor.clear.cgColor
        progressBackgroundLayer.lineCap = .round
        progressBackgroundLayer.position = CGPoint(x: view.bounds.width / 2 - progressSize / 2, y: 20)
        headerView.layer.addSublayer(progressBackgroundLayer)

        progressRingLayer = CAShapeLayer()
        progressRingLayer.path = circularPath.cgPath
        progressRingLayer.strokeColor = UIColor.systemGreen.cgColor
        progressRingLayer.lineWidth = 10
        progressRingLayer.fillColor = UIColor.clear.cgColor
        progressRingLayer.lineCap = .round
        progressRingLayer.strokeEnd = 0
        progressRingLayer.position = CGPoint(x: view.bounds.width / 2 - progressSize / 2, y: 20)
        headerView.layer.addSublayer(progressRingLayer)

        percentageLabel = UILabel()
        percentageLabel.font = .systemFont(ofSize: 32, weight: .bold)
        percentageLabel.textAlignment = .center
        percentageLabel.textColor = .systemGreen
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(percentageLabel)

        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ChecklistCell.self, forCellReuseIdentifier: "ChecklistCell")
        tableView.backgroundColor = .clear
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 50
        tableView.tintColor = .systemGreen
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 140),
            percentageLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            percentageLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            percentageLabel.widthAnchor.constraint(lessThanOrEqualTo: headerView.widthAnchor, constant: -100),
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        updateProgressView()
    }

    private func setupViewModel() {
        viewModel.onItemsChanged = { [weak self] in
            self?.tableView.reloadData()
            self?.updateProgressView()
        }
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus.circle.fill"),
            style: .plain,
            target: self,
            action: #selector(addButtonTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = .systemGreen
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Edit",
            style: .plain,
            target: self,
            action: #selector(editButtonTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .systemGreen
    }

    @objc private func editButtonTapped() {
        tableView.setEditing(!tableView.isEditing, animated: true)
        navigationItem.leftBarButtonItem?.title = tableView.isEditing ? "Done" : "Edit"
        navigationItem.leftBarButtonItem?.tintColor = .systemGreen
    }

    private func updateProgressView() {
        let percentage = viewModel.completionPercentage / 100.0
        percentageLabel.text = String(format: "%.0f%%", viewModel.completionPercentage)
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.5)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeInEaseOut))
        progressRingLayer.strokeEnd = percentage
        CATransaction.commit()
        progressRingLayer.strokeColor = UIColor.systemGreen.cgColor
        percentageLabel.textColor = .systemGreen
    }

    @objc private func addButtonTapped() {
        let alert = UIAlertController(title: "Add Item", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Item name"
            textField.keyboardType = .asciiCapable
            textField.autocorrectionType = .no
        }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self, weak alert] _ in
            guard let title = alert?.textFields?.first?.text, !title.isEmpty else { return }
            self?.viewModel.addItem(ChecklistItem(title: title, category: .other))
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension ChecklistViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        viewModel.itemsByCategory().count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.itemsByCategory()[section].items.count
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        viewModel.itemsByCategory()[section].category.rawValue
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ChecklistCell", for: indexPath) as! ChecklistCell
        let item = viewModel.itemsByCategory()[indexPath.section].items[indexPath.row]
        cell.configure(with: item)
        return cell
    }
}

extension ChecklistViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let categoryItems = viewModel.itemsByCategory()[indexPath.section].items
        let item = categoryItems[indexPath.row]
        if let actualIndex = viewModel.items.firstIndex(where: { $0.id == item.id }) {
            viewModel.toggleCompletion(at: actualIndex)
        }
    }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let categoryItems = viewModel.itemsByCategory()[indexPath.section].items
            let item = categoryItems[indexPath.row]
            if let actualIndex = viewModel.items.firstIndex(where: { $0.id == item.id }) {
                viewModel.deleteItem(at: actualIndex)
            }
        }
    }
}

class ChecklistCell: UITableViewCell {
    private let iconView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 20
        view.backgroundColor = .systemGreen.withAlphaComponent(0.1)
        return view
    }()
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .systemGreen
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    private let notesLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.numberOfLines = 2
        label.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        return label
    }()
    private let checkmarkView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .systemGreen
        imageView.image = UIImage(systemName: "checkmark.circle.fill")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(iconView)
        iconView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(notesLabel)
        contentView.addSubview(checkmarkView)
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconView.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 10),
            iconView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10),
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: checkmarkView.leadingAnchor, constant: -12),
            titleLabel.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 10),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10),
            notesLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            notesLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            notesLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            notesLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            checkmarkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            checkmarkView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkmarkView.widthAnchor.constraint(equalToConstant: 28),
            checkmarkView.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with item: ChecklistItem) {
        notesLabel.text = item.notes
        notesLabel.isHidden = item.notes?.isEmpty ?? true
        let iconName: String
        switch item.category {
        case .passport: iconName = "doc.text.fill"
        case .visa: iconName = "globe.americas.fill"
        case .ticket: iconName = "airplane"
        case .accommodation: iconName = "bed.double.fill"
        case .insurance: iconName = "shield.fill"
        case .other: iconName = "star.fill"
        }
        iconImageView.image = UIImage(systemName: iconName)
        if item.isCompleted {
            titleLabel.attributedText = NSAttributedString(string: item.title, attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue])
            titleLabel.textColor = .secondaryLabel
            checkmarkView.isHidden = false
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = item.title
            titleLabel.textColor = .label
            checkmarkView.isHidden = true
        }
        iconView.backgroundColor = .systemGreen.withAlphaComponent(0.1)
        iconImageView.tintColor = .systemGreen
    }
}
