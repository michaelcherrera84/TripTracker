//
//  PreviewTrip.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/6/26.
//

import Foundation

enum PreviewTrip {
    static func make() -> Trip {
        let trip = Trip()
        let startTime = Date(timeIntervalSince1970: 1_796_200_000)

        trip.startedAt = startTime
        trip.endedAt = startTime.addingTimeInterval(2_100)
        trip.startName = "Downtown pickup"
        trip.startAddress = "100 Main Street, Chicago, IL"
        trip.endName = "Final destination"
        trip.endAddress = "500 North Michigan Avenue, Chicago, IL"
        trip.deliveryMode = true
        trip.totalDistance = 12_400
        trip.averageSpeed = 5.9
        trip.maxSpeed = 13.4

        let stop = Stop(
            arrival: startTime.addingTimeInterval(900),
            departure: startTime.addingTimeInterval(1_200),
            latitude: 41.8885,
            longitude: -87.6354,
            name: "Delivery stop",
            address: "300 West Madison Street, Chicago, IL",
            rating: 5,
            notes: "Sample preview stop",
            trip: trip
        )
        trip.stops = [stop]

        trip.locationPoints = [
            LocationPoint(
                sequence: 0,
                timestamp: startTime,
                latitude: 41.8781,
                longitude: -87.6298,
                speed: 0,
                course: 90,
                horizontalAccuracy: 5,
                trip: trip
            ),
            LocationPoint(
                sequence: 1,
                timestamp: stop.arrival,
                latitude: stop.latitude,
                longitude: stop.longitude,
                speed: 0,
                course: 45,
                horizontalAccuracy: 5,
                trip: trip
            ),
            LocationPoint(
                sequence: 2,
                timestamp: trip.endedAt ?? startTime,
                latitude: 41.8917,
                longitude: -87.6244,
                speed: 0,
                course: 0,
                horizontalAccuracy: 5,
                trip: trip
            )
        ]

        return trip
    }
}
