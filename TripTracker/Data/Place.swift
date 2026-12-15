//
//  Place.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/4/26.
//

import CoreLocation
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

    var clLocation: CLLocation {
        return CLLocation(latitude: latitude, longitude: longitude)
    }

    init(
        name: String,
        address: String,
        notes: String? = nil,
        latitude: Double,
        longitude: Double
    ) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.notes = notes
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = .now
    }
}
