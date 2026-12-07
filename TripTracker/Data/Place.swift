//
//  Place.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/4/26.
//

import Foundation
import SwiftData

@Model
class Place {
    @Attribute(.unique)
    var id: UUID

    var name: String
    var address: String

    var latitude: Double
    var longitude: Double

    var notes: String?

    var createdAt: Date
    var lastUsedAt: Date?

    init(
        name: String,
        address: String,
        latitude: Double,
        longitude: Double
    ) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = .now
    }
}
