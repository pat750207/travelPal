//
//  ItineraryViewModel.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

class ItineraryViewModel {

    private(set) var items: [ItineraryItem] = [] {
        didSet {
            TravelDataManager.shared.saveItinerary(items)
            onItemsChanged?()
        }
    }

    var onItemsChanged: (() -> Void)?

    init() {
        loadItems()
    }

    func loadItems() {
        items = TravelDataManager.shared.loadItinerary()
        sortItems()
    }

    func addItem(_ item: ItineraryItem) {
        items.append(item)
        sortItems()
    }

    func updateItem(at index: Int, with item: ItineraryItem) {
        guard index < items.count else { return }
        items[index] = item
        sortItems()
    }

    func deleteItem(at index: Int) {
        guard index < items.count else { return }
        items.remove(at: index)
    }

    private func sortItems() {
        items.sort { $0.date < $1.date }
    }

    func itemsByDate() -> [(date: Date, items: [ItineraryItem])] {
        var grouped: [Date: [ItineraryItem]] = [:]
        let calendar = Calendar.current
        for item in items {
            let dateComponents = calendar.dateComponents([.year, .month, .day], from: item.date)
            if let normalizedDate = calendar.date(from: dateComponents) {
                grouped[normalizedDate, default: []].append(item)
            }
        }
        return grouped.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
    }

    var totalEstimatedCost: Double {
        return items.compactMap { $0.cost }.reduce(0, +)
    }
}
