//
//  PreviewTrips.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/6/26.
//

import Foundation

enum PreviewTrips: CaseIterable {
    case HospitalStop, BankAndHouseStop

    var trip: Trip {
        switch self {
        case .HospitalStop:
            let trip = Trip()

            trip.startedAt = Date.make(
                month: 1,
                day: 1,
                year: 2026,
                hour: 11,
                minute: 50
            )
            trip.endedAt = Date.make(
                month: 1,
                day: 1,
                year: 2026,
                hour: 12,
                minute: 20
            )
            trip.startName = PreviewPlaces.StagingArea.place.name
            trip.startAddress = PreviewPlaces.StagingArea.place.address
            trip.startPlace = PreviewPlaces.StagingArea.place
            trip.endName = PreviewPlaces.StagingArea.place.name
            trip.endAddress = PreviewPlaces.StagingArea.place.address
            trip.endPlace = PreviewPlaces.StagingArea.place
            trip.totalDistance = 4023.36
            trip.averageSpeed = 4.4704
            trip.maxSpeed = 13.4112
            trip.deliveryMode = true
            trip.stops = [PreviewStops.Hospital.stop]
            trip.stops.first!.trip = trip
            trip.locationPoints = [
                LocationPoint(
                    sequence: 1,
                    timestamp: trip.startedAt,
                    latitude: trip.startPlace!.latitude,
                    longitude: trip.startPlace!.longitude,
                    speed: 0,
                    course: 135,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 2,
                    timestamp: trip.startedAt.addingTimeInterval(60),
                    latitude: 30.158643851384294,
                    longitude: -92.04749150800792,
                    speed: 4.5,
                    course: 225,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 3,
                    timestamp: trip.startedAt.addingTimeInterval(90),
                    latitude: 30.158126326793496,
                    longitude: -92.04805014860638,
                    speed: 2.5,
                    course: 135,
                    horizontalAccuracy: 3,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 4,
                    timestamp: trip.startedAt.addingTimeInterval(120),
                    latitude: 30.15752254467142,
                    longitude: -92.04741170220814,
                    speed: 2.5,
                    course: 45,
                    horizontalAccuracy: 3,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 5,
                    timestamp: trip.startedAt.addingTimeInterval(180),
                    latitude: 30.159292943480942,
                    longitude: -92.04541578624222,
                    speed: 6.5,
                    course: 135,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 6,
                    timestamp: trip.stops.first!.arrival,
                    latitude: trip.stops.first!.latitude,
                    longitude: trip.stops.first!.longitude,
                    speed: 0,
                    course: 0,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 7,
                    timestamp: trip.stops.first!.departure!,
                    latitude: trip.stops.first!.latitude,
                    longitude: trip.stops.first!.longitude,
                    speed: 6.5,
                    course: 315,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 8,
                    timestamp: trip.stops.first!.departure!.addingTimeInterval(
                        240
                    ),
                    latitude: 30.159292943480942,
                    longitude: -92.04541578624222,
                    speed: 6.5,
                    course: 225,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 9,
                    timestamp: trip.stops.first!.departure!.addingTimeInterval(
                        300
                    ),
                    latitude: 30.15752254467142,
                    longitude: -92.04741170220814,
                    speed: 2.5,
                    course: 315,
                    horizontalAccuracy: 3,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 10,
                    timestamp: trip.stops.first!.departure!.addingTimeInterval(
                        330
                    ),
                    latitude: 30.158126326793496,
                    longitude: -92.04805014860638,
                    speed: 2.5,
                    course: 45,
                    horizontalAccuracy: 3,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 11,
                    timestamp: trip.stops.first!.departure!.addingTimeInterval(
                        360
                    ),
                    latitude: 30.158643851384294,
                    longitude: -92.04749150800792,
                    speed: 4.5,
                    course: 315,
                    horizontalAccuracy: 5,
                    trip: trip
                ),

                LocationPoint(
                    sequence: 12,
                    timestamp: trip.endedAt!,
                    latitude: trip.endPlace!.latitude,
                    longitude: trip.endPlace!.longitude,
                    speed: 0,
                    course: 0,
                    horizontalAccuracy: 5,
                    trip: trip
                ),
            ]
            trip.company = PreviewCompanies.DoorDash.company

            return trip

        case .BankAndHouseStop:
            let trip = Trip()

            return trip
        }
    }

    static var trips: [Trip] {
        allCases.map(\.trip)
    }
}
