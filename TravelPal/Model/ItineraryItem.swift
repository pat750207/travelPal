//
//  ItineraryItem.swift
//  TravelPal
//  Created by Pat Chang
//

import Foundation

struct ItineraryItem: Codable, Identifiable {
    var id: UUID
    var date: Date
    var location: String
    var activity: String
    var startTime: Date?
    var endTime: Date?
    var cost: Double?
    var notes: String?

    init(id: UUID = UUID(), date: Date, location: String, activity: String, startTime: Date? = nil, endTime: Date? = nil, cost: Double? = nil, notes: String? = nil) {
        self.id = id
        self.date = date
        self.location = location
        self.activity = activity
        self.startTime = startTime
        self.endTime = endTime
        self.cost = cost
        self.notes = notes
    }
}
