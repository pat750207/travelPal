//
//  BudgetItem.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

struct BudgetItem: Codable, Identifiable {
    var id: UUID
    var category: BudgetCategory
    var amount: Double
    var date: Date
    var description: String
    var currency: String

    init(id: UUID = UUID(), category: BudgetCategory, amount: Double, date: Date = Date(), description: String, currency: String = "TWD") {
        self.id = id
        self.category = category
        self.amount = amount
        self.date = date
        self.description = description
        self.currency = currency
    }
}

enum BudgetCategory: String, Codable, CaseIterable {
    case transportation = "Transportation"
    case accommodation = "Accommodation"
    case food = "Food"
    case activities = "Activities"
    case shopping = "Shopping"
    case other = "Other"
}
