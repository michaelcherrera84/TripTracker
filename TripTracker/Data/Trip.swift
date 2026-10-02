//
//  Trip.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import Foundation
import SwiftData

@Model
class Trip {
    @Attribute(.unique)
    var id: UUID

    var startedAt: Date
    var endedAt: Date?

    var totalDistance: Double
    var averageSpeed: Double
    var maxSpeed: Double

    var deliveryMode: Bool

    @Relationship(deleteRule: .cascade)
    var stops: [Stop] = []

    @Relationship(deleteRule: .cascade)
    var locationPoints: [LocationPoint] = []

    init() {
        id = UUID()
        startedAt = .now
        totalDistance = 0
        averageSpeed = 0
        maxSpeed = 0
        deliveryMode = false
    }
}

extension Trip {
    var duration: TimeInterval {
        (endedAt ?? Date()).timeIntervalSince(startedAt)
    }

    var legDuration: TimeInterval {
        if let lastStop = stops.last {
            guard let departure = lastStop.departure else {
                return 0
            }

            return Date().timeIntervalSince(departure)
        }

        return Date().timeIntervalSince(startedAt)
    }

    var totalMiles: Double {
        totalDistance / 1609.344
    }
}
