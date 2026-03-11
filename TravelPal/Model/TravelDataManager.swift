//
//  TravelDataManager.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

class TravelDataManager {
    static let shared = TravelDataManager()

    private let checklistKey = "TravelPalChecklistItems"
    private let packingKey = "TravelPalPackingItems"
    private let itineraryKey = "TravelPalItineraryItems"
    private let budgetKey = "TravelPalBudgetItems"

    private init() {}

    func saveChecklists(_ items: [ChecklistItem]) {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: checklistKey)
        }
    }

    func loadChecklists() -> [ChecklistItem] {
        guard let data = UserDefaults.standard.data(forKey: checklistKey),
              let items = try? JSONDecoder().decode([ChecklistItem].self, from: data) else {
            return []
        }
        return items
    }

    func savePackingList(_ items: [PackingItem]) {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: packingKey)
        }
    }

    func loadPackingList() -> [PackingItem] {
        guard let data = UserDefaults.standard.data(forKey: packingKey),
              let items = try? JSONDecoder().decode([PackingItem].self, from: data) else {
            return []
        }
        return items
    }

    func saveItinerary(_ items: [ItineraryItem]) {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: itineraryKey)
        }
    }

    func loadItinerary() -> [ItineraryItem] {
        guard let data = UserDefaults.standard.data(forKey: itineraryKey),
              let items = try? JSONDecoder().decode([ItineraryItem].self, from: data) else {
            return []
        }
        return items
    }

    func saveBudget(_ items: [BudgetItem]) {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: budgetKey)
        }
    }

    func loadBudget() -> [BudgetItem] {
        guard let data = UserDefaults.standard.data(forKey: budgetKey),
              let items = try? JSONDecoder().decode([BudgetItem].self, from: data) else {
            return []
        }
        return items
    }

    func clearAllData() {
        UserDefaults.standard.removeObject(forKey: checklistKey)
        UserDefaults.standard.removeObject(forKey: packingKey)
        UserDefaults.standard.removeObject(forKey: itineraryKey)
        UserDefaults.standard.removeObject(forKey: budgetKey)
    }
}
