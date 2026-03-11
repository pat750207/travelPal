//
//  PackingItem.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

struct PackingItem: Codable, Identifiable {
    var id: UUID
    var name: String
    var category: PackingCategory
    var quantity: Int
    var isPacked: Bool
    var notes: String?

    init(id: UUID = UUID(), name: String, category: PackingCategory, quantity: Int = 1, isPacked: Bool = false, notes: String? = nil) {
        self.id = id
        self.name = name
        self.category = category
        self.quantity = quantity
        self.isPacked = isPacked
        self.notes = notes
    }
}

enum PackingCategory: String, Codable, CaseIterable {
    case clothing = "Clothing"
    case toiletries = "Toiletries"
    case electronics = "Electronics"
    case documents = "Documents"
    case medication = "Medication"
    case other = "Other"
}
