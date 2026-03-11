//
//  PackingListViewController.swift
//  TravelPal
//  Created by Pat Chang
//

import UIKit

class PackingListViewController: UIViewController {

    private let viewModel = PackingListViewModel()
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
        view.tintColor = .systemOrange
        navigationController?.navigationBar.tintColor = .systemOrange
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
            UIColor.systemOrange.withAlphaComponent(0.1).cgColor,
            UIColor.systemBackground.cgColor
        ]
        gradientLayer.locations = [0.0, 0.3]
        view.layer.insertSublayer(gradientLayer, at: 0)
        headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = .clear
        view.addSubview(headerView)
        let progressSize: CGFloat = 100
        let circularPath = UIBezierPath(arcCenter: CGPoint(x: progressSize / 2, y: progressSize / 2), radius: progressSize / 2, startAngle: -CGFloat.pi / 2, endAngle: 3 * CGFloat.pi / 2, clockwise: true)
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
        progressRingLayer.strokeColor = UIColor.systemOrange.cgColor
        progressRingLayer.lineWidth = 10
        progressRingLayer.fillColor = UIColor.clear.cgColor
        progressRingLayer.lineCap = .round
        progressRingLayer.strokeEnd = 0
        progressRingLayer.position = CGPoint(x: view.bounds.width / 2 - progressSize / 2, y: 20)
        headerView.layer.addSublayer(progressRingLayer)
        percentageLabel = UILabel()
        percentageLabel.font = .systemFont(ofSize: 32, weight: .bold)
        percentageLabel.textAlignment = .center
        percentageLabel.textColor = .systemOrange
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(percentageLabel)
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(PackingCell.self, forCellReuseIdentifier: "PackingCell")
        tableView.backgroundColor = .clear
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        tableView.tintColor = .systemOrange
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
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "plus.circle.fill"), style: .plain, target: self, action: #selector(addButtonTapped))
        navigationItem.rightBarButtonItem?.tintColor = .systemOrange
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Edit", style: .plain, target: self, action: #selector(editButtonTapped))
        navigationItem.leftBarButtonItem?.tintColor = .systemOrange
    }

    @objc private func editButtonTapped() {
        tableView.setEditing(!tableView.isEditing, animated: true)
        navigationItem.leftBarButtonItem?.title = tableView.isEditing ? "Done" : "Edit"
        navigationItem.leftBarButtonItem?.tintColor = .systemOrange
    }

    private func updateProgressView() {
        let percentage = viewModel.packingPercentage / 100.0
        percentageLabel.text = String(format: "%.0f%%", viewModel.packingPercentage)
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.5)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeInEaseOut))
        progressRingLayer.strokeEnd = percentage
        CATransaction.commit()
        let color = viewModel.packingPercentage == 100 ? UIColor.systemGreen : UIColor.systemOrange
        progressRingLayer.strokeColor = color.cgColor
        percentageLabel.textColor = color
    }

    @objc private func addButtonTapped() {
        let alert = UIAlertController(title: "Add Packing Item", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Item name"; $0.keyboardType = .asciiCapable; $0.autocorrectionType = .no }
        alert.addTextField { $0.placeholder = "Quantity (e.g. 2)"; $0.keyboardType = .asciiCapableNumberPad }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self, weak alert] _ in
            guard let name = alert?.textFields?[0].text, !name.isEmpty,
                  let quantityText = alert?.textFields?[1].text,
                  let quantity = Int(quantityText), quantity > 0 else { return }
            self?.viewModel.addItem(PackingItem(name: name, category: .other, quantity: quantity))
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension PackingListViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int { viewModel.itemsByCategory().count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { viewModel.itemsByCategory()[section].items.count }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { viewModel.itemsByCategory()[section].category.rawValue }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PackingCell", for: indexPath) as! PackingCell
        cell.configure(with: viewModel.itemsByCategory()[indexPath.section].items[indexPath.row])
        return cell
    }
}

extension PackingListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = viewModel.itemsByCategory()[indexPath.section].items[indexPath.row]
        if let idx = viewModel.items.firstIndex(where: { $0.id == item.id }) { viewModel.togglePacked(at: idx) }
    }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let item = viewModel.itemsByCategory()[indexPath.section].items[indexPath.row]
            if let idx = viewModel.items.firstIndex(where: { $0.id == item.id }) { viewModel.deleteItem(at: idx) }
        }
    }
}

class PackingCell: UITableViewCell {
    private let iconView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 20
        v.backgroundColor = .systemOrange.withAlphaComponent(0.1)
        return v
    }()
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.tintColor = .systemOrange
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 16, weight: .medium)
        return l
    }()
    private let quantityBadge: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 12, weight: .bold)
        l.textColor = .white
        l.backgroundColor = .systemOrange
        l.textAlignment = .center
        l.layer.cornerRadius = 10
        l.layer.masksToBounds = true
        return l
    }()
    private let checkmarkView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.tintColor = .systemGreen
        iv.image = UIImage(systemName: "checkmark.circle.fill")
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(iconView)
        iconView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(quantityBadge)
        contentView.addSubview(checkmarkView)
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: quantityBadge.leadingAnchor, constant: -8),
            quantityBadge.trailingAnchor.constraint(equalTo: checkmarkView.leadingAnchor, constant: -8),
            quantityBadge.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            quantityBadge.heightAnchor.constraint(equalToConstant: 20),
            checkmarkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            checkmarkView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkmarkView.widthAnchor.constraint(equalToConstant: 28),
            checkmarkView.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with item: PackingItem) {
        quantityBadge.text = "\(item.quantity)"
        let font = UIFont.systemFont(ofSize: 12, weight: .bold)
        let textWidth = (quantityBadge.text! as NSString).size(withAttributes: [.font: font]).width
        NSLayoutConstraint.deactivate(quantityBadge.constraints.filter { $0.firstAttribute == .width })
        quantityBadge.widthAnchor.constraint(equalToConstant: max(textWidth + 12, 24)).isActive = true
        quantityBadge.layer.cornerRadius = 10
        let iconName: String
        switch item.category {
        case .clothing: iconName = "tshirt.fill"
        case .toiletries: iconName = "drop.fill"
        case .electronics: iconName = "bolt.fill"
        case .documents: iconName = "doc.fill"
        case .medication: iconName = "cross.case.fill"
        case .other: iconName = "cube.fill"
        }
        iconImageView.image = UIImage(systemName: iconName)
        if item.isPacked {
            titleLabel.attributedText = NSAttributedString(string: item.name, attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue])
            titleLabel.textColor = .secondaryLabel
            checkmarkView.isHidden = false
            iconView.backgroundColor = .systemGray5
            iconImageView.tintColor = .systemGray
            quantityBadge.backgroundColor = .systemGray
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = item.name
            titleLabel.textColor = .label
            checkmarkView.isHidden = true
            iconView.backgroundColor = .systemOrange.withAlphaComponent(0.1)
            iconImageView.tintColor = .systemOrange
            quantityBadge.backgroundColor = .systemOrange
        }
    }
}
