//
//  LocationPoint.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import Foundation
import SwiftData

@Model
class LocationPoint {
    var sequence: Int
    var timestamp: Date

    var latitude: Double
    var longitude: Double

    var speed: Double
    var course: Double
    var horizontalAccuracy: Double

    var trip: Trip?

    init(sequence: Int, timestamp: Date, latitude: Double, longitude: Double, speed: Double, course: Double, horizontalAccuracy: Double, trip: Trip? = nil) {
        self.sequence = sequence
        self.timestamp = timestamp
        self.latitude = latitude
        self.longitude = longitude
        self.speed = speed
        self.course = course
        self.horizontalAccuracy = horizontalAccuracy
        self.trip = trip
    }
}
