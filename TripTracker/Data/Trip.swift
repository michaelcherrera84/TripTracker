//
//  Trip.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import CoreLocation
import Foundation
import SwiftData

@Model
class Trip {
    @Attribute(.unique)
    var id: UUID

    var startedAt: Date
    var endedAt: Date?

    var startName: String?
    var startAddress: String?
    var startPlace: Place?

    var endName: String?
    var endAddress: String?
    var endPlace: Place?

    var totalDistance: Double
    var averageSpeed: Double
    var maxSpeed: Double

    var deliveryMode: Bool

    @Relationship(deleteRule: .cascade)
    var stops: [Stop] = []

    @Relationship(deleteRule: .cascade)
    var locationPoints: [LocationPoint] = []

    @Relationship(deleteRule: .nullify)
    var company: Company?

    var totalTips: Decimal {
        stops.reduce(Decimal.zero) { total, stop in
            total + stop.tips.reduce(Decimal.zero) { $0 + $1.value }
        }
    }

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

    var coordinates: [CLLocationCoordinate2D] {
        let sortedPoints = locationPoints.sorted { $0.sequence < $1.sequence }

        return sortedPoints.map { point in
            CLLocationCoordinate2D(latitude: point.latitude, longitude: point.longitude)
        }
    }
}
