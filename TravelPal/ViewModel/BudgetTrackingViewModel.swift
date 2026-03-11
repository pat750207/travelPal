//
//  BudgetTrackingViewModel.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

class BudgetTrackingViewModel {

    private(set) var items: [BudgetItem] = [] {
        didSet {
            TravelDataManager.shared.saveBudget(items)
            onItemsChanged?()
        }
    }

    var onItemsChanged: (() -> Void)?

    init() {
        loadItems()
    }

    func loadItems() {
        items = TravelDataManager.shared.loadBudget()
        sortItems()
    }

    func addItem(_ item: BudgetItem) {
        items.append(item)
        sortItems()
    }

    func updateItem(at index: Int, with item: BudgetItem) {
        guard index < items.count else { return }
        items[index] = item
        sortItems()
    }

    func deleteItem(at index: Int) {
        guard index < items.count else { return }
        items.remove(at: index)
    }

    private func sortItems() {
        items.sort { $0.date > $1.date }
    }

    func itemsByCategory() -> [(category: BudgetCategory, items: [BudgetItem], total: Double)] {
        var result: [(BudgetCategory, [BudgetItem], Double)] = []
        for category in BudgetCategory.allCases {
            let categoryItems = items.filter { $0.category == category }
            if !categoryItems.isEmpty {
                let total = categoryItems.reduce(0) { $0 + $1.amount }
                result.append((category, categoryItems, total))
            }
        }
        return result
    }

    var totalSpending: Double {
        return items.reduce(0) { $0 + $1.amount }
    }

    func spendingByCategory(_ category: BudgetCategory) -> Double {
        return items.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
    }
}
