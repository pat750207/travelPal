//
//  BudgetTrackingViewController.swift
//  TravelPal
//  Created by Pat Chang
//

import UIKit

class BudgetTrackingViewController: UIViewController {

    private let viewModel = BudgetTrackingViewModel()
    private var tableView: UITableView!
    private var headerView: UIView!
    private var totalCardView: UIView!
    private var totalAmountLabel: UILabel!
    private var totalTitleLabel: UILabel!
    private var walletIconView: UIImageView!
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateStyle = .short
        f.timeStyle = .short
        return f
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
        setupNavigationBar()
        view.tintColor = .systemRed
        navigationController?.navigationBar.tintColor = .systemRed
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let gradientLayer = view.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = view.bounds
        }
    }

    private func setupUI() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [UIColor.systemRed.withAlphaComponent(0.1).cgColor, UIColor.systemBackground.cgColor]
        gradientLayer.locations = [0.0, 0.3]
        view.layer.insertSublayer(gradientLayer, at: 0)
        headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = .clear
        view.addSubview(headerView)
        totalCardView = UIView()
        totalCardView.translatesAutoresizingMaskIntoConstraints = false
        totalCardView.backgroundColor = .systemRed.withAlphaComponent(0.1)
        totalCardView.layer.cornerRadius = 20
        totalCardView.layer.shadowColor = UIColor.black.cgColor
        totalCardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        totalCardView.layer.shadowRadius = 8
        totalCardView.layer.shadowOpacity = 0.1
        headerView.addSubview(totalCardView)
        walletIconView = UIImageView(image: UIImage(systemName: "creditcard.fill"))
        walletIconView.translatesAutoresizingMaskIntoConstraints = false
        walletIconView.tintColor = .systemRed
        walletIconView.contentMode = .scaleAspectFit
        totalCardView.addSubview(walletIconView)
        totalTitleLabel = UILabel()
        totalTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        totalTitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        totalTitleLabel.textColor = .secondaryLabel
        totalTitleLabel.text = "Total Spending"
        totalCardView.addSubview(totalTitleLabel)
        totalAmountLabel = UILabel()
        totalAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        totalAmountLabel.font = .systemFont(ofSize: 36, weight: .bold)
        totalAmountLabel.textColor = .systemRed
        totalCardView.addSubview(totalAmountLabel)
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BudgetCell.self, forCellReuseIdentifier: "BudgetCell")
        tableView.backgroundColor = .clear
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 70
        tableView.tintColor = .systemRed
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 140),
            totalCardView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            totalCardView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            totalCardView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            totalCardView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16),
            walletIconView.topAnchor.constraint(equalTo: totalCardView.topAnchor, constant: 16),
            walletIconView.leadingAnchor.constraint(equalTo: totalCardView.leadingAnchor, constant: 20),
            walletIconView.widthAnchor.constraint(equalToConstant: 32),
            walletIconView.heightAnchor.constraint(equalToConstant: 32),
            totalTitleLabel.topAnchor.constraint(equalTo: walletIconView.bottomAnchor, constant: 8),
            totalTitleLabel.leadingAnchor.constraint(equalTo: totalCardView.leadingAnchor, constant: 20),
            totalAmountLabel.topAnchor.constraint(equalTo: totalTitleLabel.bottomAnchor, constant: 4),
            totalAmountLabel.leadingAnchor.constraint(equalTo: totalCardView.leadingAnchor, constant: 20),
            totalAmountLabel.bottomAnchor.constraint(lessThanOrEqualTo: totalCardView.bottomAnchor, constant: -16),
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        updateTotalView()
    }

    private func setupViewModel() {
        viewModel.onItemsChanged = { [weak self] in
            self?.tableView.reloadData()
            self?.updateTotalView()
        }
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "plus.circle.fill"), style: .plain, target: self, action: #selector(addButtonTapped))
        navigationItem.rightBarButtonItem?.tintColor = .systemRed
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Edit", style: .plain, target: self, action: #selector(editButtonTapped))
        navigationItem.leftBarButtonItem?.tintColor = .systemRed
    }

    @objc private func editButtonTapped() {
        tableView.setEditing(!tableView.isEditing, animated: true)
        navigationItem.leftBarButtonItem?.title = tableView.isEditing ? "Done" : "Edit"
        navigationItem.leftBarButtonItem?.tintColor = .systemRed
    }

    private func updateTotalView() {
        totalAmountLabel.text = String(format: "$%.2f", viewModel.totalSpending)
        UIView.animate(withDuration: 0.3) { self.totalAmountLabel.transform = CGAffineTransform(scaleX: 1.1, y: 1.1) } completion: { _ in
            UIView.animate(withDuration: 0.2) { self.totalAmountLabel.transform = .identity }
        }
    }

    @objc private func addButtonTapped() {
        let alert = UIAlertController(title: "Add Expense", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Description"; $0.keyboardType = .asciiCapable; $0.autocorrectionType = .no }
        alert.addTextField { $0.placeholder = "Amount (e.g. 50.75)"; $0.keyboardType = .asciiCapableNumberPad }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self, weak alert] _ in
            guard let description = alert?.textFields?[0].text, !description.isEmpty,
                  let amountText = alert?.textFields?[1].text,
                  let amount = Double(amountText), amount > 0 else { return }
            self?.viewModel.addItem(BudgetItem(category: .other, amount: amount, description: description))
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension BudgetTrackingViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int { viewModel.itemsByCategory().count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { viewModel.itemsByCategory()[section].items.count }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        let d = viewModel.itemsByCategory()[section]
        return String(format: "%@ (Total: $%.2f)", d.category.rawValue, d.total)
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BudgetCell", for: indexPath) as! BudgetCell
        cell.configure(with: viewModel.itemsByCategory()[indexPath.section].items[indexPath.row], dateFormatter: dateFormatter)
        return cell
    }
}

extension BudgetTrackingViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { tableView.deselectRow(at: indexPath, animated: true) }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let item = viewModel.itemsByCategory()[indexPath.section].items[indexPath.row]
            if let idx = viewModel.items.firstIndex(where: { $0.id == item.id }) { viewModel.deleteItem(at: idx) }
        }
    }
}

class BudgetCell: UITableViewCell {
    private let categoryColorView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 4
        return v
    }()
    private let iconView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 20
        v.backgroundColor = .systemRed.withAlphaComponent(0.1)
        return v
    }()
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.tintColor = .systemRed
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    private let descriptionLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 16, weight: .medium)
        return l
    }()
    private let dateLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 12)
        l.textColor = .tertiaryLabel
        return l
    }()
    private let amountLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 18, weight: .bold)
        l.textColor = .systemRed
        return l
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(categoryColorView)
        contentView.addSubview(iconView)
        iconView.addSubview(iconImageView)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(amountLabel)
        NSLayoutConstraint.activate([
            categoryColorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            categoryColorView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            categoryColorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            categoryColorView.widthAnchor.constraint(equalToConstant: 4),
            iconView.leadingAnchor.constraint(equalTo: categoryColorView.trailingAnchor, constant: 12),
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            descriptionLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            descriptionLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            descriptionLabel.trailingAnchor.constraint(equalTo: amountLabel.leadingAnchor, constant: -8),
            dateLabel.leadingAnchor.constraint(equalTo: descriptionLabel.leadingAnchor),
            dateLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 4),
            dateLabel.trailingAnchor.constraint(equalTo: descriptionLabel.trailingAnchor),
            dateLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12),
            amountLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            amountLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with item: BudgetItem, dateFormatter: DateFormatter) {
        descriptionLabel.text = item.description
        dateLabel.text = dateFormatter.string(from: item.date)
        amountLabel.text = String(format: "$%.2f", item.amount)
        let (iconName, color): (String, UIColor)
        switch item.category {
        case .transportation: (iconName, color) = ("car.fill", .systemBlue)
        case .accommodation: (iconName, color) = ("bed.double.fill", .systemIndigo)
        case .food: (iconName, color) = ("fork.knife", .systemOrange)
        case .activities: (iconName, color) = ("ticket.fill", .systemGreen)
        case .shopping: (iconName, color) = ("bag.fill", .systemPink)
        case .other: (iconName, color) = ("circle.fill", .systemGray)
        }
        iconImageView.image = UIImage(systemName: iconName)
        iconImageView.tintColor = color
        iconView.backgroundColor = color.withAlphaComponent(0.1)
        categoryColorView.backgroundColor = color
    }
}
