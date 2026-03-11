//
//  ItineraryViewController.swift
//  TravelPal
//  Created by Pat Chang
//

import UIKit

class ItineraryViewController: UIViewController {

    private let viewModel = ItineraryViewModel()
    private var tableView: UITableView!
    private var headerView: UIView!
    private var summaryCardView: UIView!
    private var daysLabel: UILabel!
    private var costLabel: UILabel!
    private var daysIconView: UIImageView!
    private var costIconView: UIImageView!
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()
    private let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateStyle = .none
        f.timeStyle = .short
        return f
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
        setupNavigationBar()
        view.tintColor = .systemPurple
        navigationController?.navigationBar.tintColor = .systemPurple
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
        gradientLayer.colors = [UIColor.systemPurple.withAlphaComponent(0.1).cgColor, UIColor.systemBackground.cgColor]
        gradientLayer.locations = [0.0, 0.3]
        view.layer.insertSublayer(gradientLayer, at: 0)
        headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = .clear
        view.addSubview(headerView)
        summaryCardView = UIView()
        summaryCardView.translatesAutoresizingMaskIntoConstraints = false
        summaryCardView.backgroundColor = .systemPurple.withAlphaComponent(0.1)
        summaryCardView.layer.cornerRadius = 16
        headerView.addSubview(summaryCardView)
        daysIconView = UIImageView(image: UIImage(systemName: "calendar"))
        daysIconView.translatesAutoresizingMaskIntoConstraints = false
        daysIconView.tintColor = .systemPurple
        daysIconView.contentMode = .scaleAspectFit
        summaryCardView.addSubview(daysIconView)
        daysLabel = UILabel()
        daysLabel.translatesAutoresizingMaskIntoConstraints = false
        daysLabel.font = .systemFont(ofSize: 18, weight: .bold)
        daysLabel.textColor = .systemPurple
        daysLabel.textAlignment = .center
        summaryCardView.addSubview(daysLabel)
        costIconView = UIImageView(image: UIImage(systemName: "dollarsign.circle"))
        costIconView.translatesAutoresizingMaskIntoConstraints = false
        costIconView.tintColor = .systemPurple
        costIconView.contentMode = .scaleAspectFit
        summaryCardView.addSubview(costIconView)
        costLabel = UILabel()
        costLabel.translatesAutoresizingMaskIntoConstraints = false
        costLabel.font = .systemFont(ofSize: 18, weight: .bold)
        costLabel.textColor = .systemPurple
        costLabel.textAlignment = .center
        summaryCardView.addSubview(costLabel)
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ItineraryCell.self, forCellReuseIdentifier: "ItineraryCell")
        tableView.backgroundColor = .clear
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        tableView.tintColor = .systemPurple
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 100),
            summaryCardView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            summaryCardView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            summaryCardView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            summaryCardView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16),
            daysIconView.leadingAnchor.constraint(equalTo: summaryCardView.leadingAnchor, constant: 24),
            daysIconView.centerYAnchor.constraint(equalTo: summaryCardView.centerYAnchor),
            daysIconView.widthAnchor.constraint(equalToConstant: 28),
            daysIconView.heightAnchor.constraint(equalToConstant: 28),
            daysLabel.leadingAnchor.constraint(equalTo: daysIconView.trailingAnchor, constant: 12),
            daysLabel.centerYAnchor.constraint(equalTo: summaryCardView.centerYAnchor),
            daysLabel.widthAnchor.constraint(equalToConstant: 100),
            costIconView.trailingAnchor.constraint(equalTo: costLabel.leadingAnchor, constant: -12),
            costIconView.centerYAnchor.constraint(equalTo: summaryCardView.centerYAnchor),
            costIconView.widthAnchor.constraint(equalToConstant: 28),
            costIconView.heightAnchor.constraint(equalToConstant: 28),
            costLabel.trailingAnchor.constraint(equalTo: summaryCardView.trailingAnchor, constant: -24),
            costLabel.centerYAnchor.constraint(equalTo: summaryCardView.centerYAnchor),
            costLabel.widthAnchor.constraint(equalToConstant: 100),
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        updateSummaryView()
    }

    private func setupViewModel() {
        viewModel.onItemsChanged = { [weak self] in
            self?.tableView.reloadData()
            self?.updateSummaryView()
        }
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "plus.circle.fill"), style: .plain, target: self, action: #selector(addButtonTapped))
        navigationItem.rightBarButtonItem?.tintColor = .systemPurple
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Edit", style: .plain, target: self, action: #selector(editButtonTapped))
        navigationItem.leftBarButtonItem?.tintColor = .systemPurple
    }

    @objc private func editButtonTapped() {
        tableView.setEditing(!tableView.isEditing, animated: true)
        navigationItem.leftBarButtonItem?.title = tableView.isEditing ? "Done" : "Edit"
        navigationItem.leftBarButtonItem?.tintColor = .systemPurple
    }

    private func updateSummaryView() {
        let cost = viewModel.totalEstimatedCost
        let days = viewModel.itemsByDate().count
        daysLabel.text = "\(days) Days"
        costLabel.text = String(format: "$%.0f", cost)
    }

    @objc private func addButtonTapped() {
        let alert = UIAlertController(title: "Add Itinerary", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Location"; $0.keyboardType = .asciiCapable; $0.autocorrectionType = .no }
        alert.addTextField { $0.placeholder = "Activity"; $0.keyboardType = .asciiCapable; $0.autocorrectionType = .no }
        alert.addTextField { $0.placeholder = "Cost (e.g. 100.50)"; $0.keyboardType = .asciiCapableNumberPad }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self, weak alert] _ in
            guard let location = alert?.textFields?[0].text, !location.isEmpty,
                  let activity = alert?.textFields?[1].text, !activity.isEmpty else { return }
            let costText = alert?.textFields?[2].text ?? ""
            let cost = Double(costText)
            self?.viewModel.addItem(ItineraryItem(date: Date(), location: location, activity: activity, cost: cost))
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension ItineraryViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int { viewModel.itemsByDate().count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { viewModel.itemsByDate()[section].items.count }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { dateFormatter.string(from: viewModel.itemsByDate()[section].date) }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ItineraryCell", for: indexPath) as! ItineraryCell
        cell.configure(with: viewModel.itemsByDate()[indexPath.section].items[indexPath.row], timeFormatter: timeFormatter)
        return cell
    }
}

extension ItineraryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { tableView.deselectRow(at: indexPath, animated: true) }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let item = viewModel.itemsByDate()[indexPath.section].items[indexPath.row]
            if let idx = viewModel.items.firstIndex(where: { $0.id == item.id }) { viewModel.deleteItem(at: idx) }
        }
    }
}

class ItineraryCell: UITableViewCell {
    private let iconView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 20
        v.backgroundColor = .systemPurple.withAlphaComponent(0.1)
        return v
    }()
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.tintColor = .systemPurple
        iv.contentMode = .scaleAspectFit
        iv.image = UIImage(systemName: "map.fill")
        return iv
    }()
    private let locationLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 16, weight: .semibold)
        return l
    }()
    private let activityLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        return l
    }()
    private let timeLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 12)
        l.textColor = .tertiaryLabel
        return l
    }()
    private let costLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .systemFont(ofSize: 14, weight: .medium)
        l.textColor = .systemPurple
        return l
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(iconView)
        iconView.addSubview(iconImageView)
        contentView.addSubview(locationLabel)
        contentView.addSubview(activityLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(costLabel)
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            locationLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            locationLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            locationLabel.trailingAnchor.constraint(equalTo: costLabel.leadingAnchor, constant: -8),
            activityLabel.leadingAnchor.constraint(equalTo: locationLabel.leadingAnchor),
            activityLabel.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 4),
            activityLabel.trailingAnchor.constraint(equalTo: locationLabel.trailingAnchor),
            timeLabel.leadingAnchor.constraint(equalTo: locationLabel.leadingAnchor),
            timeLabel.topAnchor.constraint(equalTo: activityLabel.bottomAnchor, constant: 4),
            timeLabel.trailingAnchor.constraint(equalTo: locationLabel.trailingAnchor),
            timeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            costLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            costLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with item: ItineraryItem, timeFormatter: DateFormatter) {
        locationLabel.text = item.location
        activityLabel.text = item.activity
        if let startTime = item.startTime {
            timeLabel.text = "⏰ " + timeFormatter.string(from: startTime)
            timeLabel.isHidden = false
        } else {
            timeLabel.isHidden = true
        }
        if let cost = item.cost {
            costLabel.text = String(format: "$%.0f", cost)
            costLabel.isHidden = false
        } else {
            costLabel.isHidden = true
        }
    }
}
