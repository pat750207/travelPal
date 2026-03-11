//
//  ChecklistItem.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

struct ChecklistItem: Codable, Identifiable {
    var id: UUID
    var title: String
    var category: CheckCategory
    var isCompleted: Bool
    var dueDate: Date?
    var notes: String?

    init(id: UUID = UUID(), title: String, category: CheckCategory, isCompleted: Bool = false, dueDate: Date? = nil, notes: String? = nil) {
        self.id = id
        self.title = title
        self.category = category
        self.isCompleted = isCompleted
        self.dueDate = dueDate
        self.notes = notes
    }
}

enum CheckCategory: String, Codable, CaseIterable {
    case passport = "Passport"
    case visa = "Visa"
    case ticket = "Ticket"
    case accommodation = "Accommodation"
    case insurance = "Insurance"
    case other = "Other"
}
