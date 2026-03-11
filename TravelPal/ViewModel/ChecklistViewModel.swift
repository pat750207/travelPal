//
//  ChecklistViewModel.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

class ChecklistViewModel {

    private(set) var items: [ChecklistItem] = [] {
        didSet {
            TravelDataManager.shared.saveChecklists(items)
            onItemsChanged?()
        }
    }

    var onItemsChanged: (() -> Void)?

    init() {
        loadItems()
    }

    func loadItems() {
        items = TravelDataManager.shared.loadChecklists()
    }

    func addItem(_ item: ChecklistItem) {
        items.append(item)
    }

    func updateItem(at index: Int, with item: ChecklistItem) {
        guard index < items.count else { return }
        items[index] = item
    }

    func deleteItem(at index: Int) {
        guard index < items.count else { return }
        items.remove(at: index)
    }

    func toggleCompletion(at index: Int) {
        guard index < items.count else { return }
        items[index].isCompleted.toggle()
    }

    func itemsByCategory() -> [(category: CheckCategory, items: [ChecklistItem])] {
        var result: [(CheckCategory, [ChecklistItem])] = []
        for category in CheckCategory.allCases {
            let categoryItems = items.filter { $0.category == category }
            if !categoryItems.isEmpty {
                result.append((category, categoryItems))
            }
        }
        return result
    }

    var completionPercentage: Double {
        guard !items.isEmpty else { return 0 }
        let completedCount = items.filter { $0.isCompleted }.count
        return Double(completedCount) / Double(items.count) * 100
    }
}
