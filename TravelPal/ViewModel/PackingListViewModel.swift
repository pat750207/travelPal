//
//  PackingListViewModel.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

class PackingListViewModel {

    private(set) var items: [PackingItem] = [] {
        didSet {
            TravelDataManager.shared.savePackingList(items)
            onItemsChanged?()
        }
    }

    var onItemsChanged: (() -> Void)?

    init() {
        loadItems()
    }

    func loadItems() {
        items = TravelDataManager.shared.loadPackingList()
    }

    func addItem(_ item: PackingItem) {
        items.append(item)
    }

    func updateItem(at index: Int, with item: PackingItem) {
        guard index < items.count else { return }
        items[index] = item
    }

    func deleteItem(at index: Int) {
        guard index < items.count else { return }
        items.remove(at: index)
    }

    func togglePacked(at index: Int) {
        guard index < items.count else { return }
        items[index].isPacked.toggle()
    }

    func itemsByCategory() -> [(category: PackingCategory, items: [PackingItem])] {
        var result: [(PackingCategory, [PackingItem])] = []
        for category in PackingCategory.allCases {
            let categoryItems = items.filter { $0.category == category }
            if !categoryItems.isEmpty {
                result.append((category, categoryItems))
            }
        }
        return result
    }

    var packingPercentage: Double {
        guard !items.isEmpty else { return 0 }
        let packedCount = items.filter { $0.isPacked }.count
        return Double(packedCount) / Double(items.count) * 100
    }
}
