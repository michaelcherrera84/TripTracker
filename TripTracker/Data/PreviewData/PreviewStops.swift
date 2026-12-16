//
//  PreviewStops.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/15/26.
//

import Foundation

enum PreviewStops: CaseIterable {
    case Hospital, Bank, House, Apple

    var stop: Stop {
        let hospital = PreviewPlaces.Hospital.place
        let bank = PreviewPlaces.Bank.place

        switch self {
        case .Hospital:
            let stop = Stop(
                arrival: Date.make(
                    month: 1,
                    day: 1,
                    year: 2026,
                    hour: 12,
                    minute: 0
                ),
                departure: Date.make(
                    month: 1,
                    day: 1,
                    year: 2026,
                    hour: 12,
                    minute: 10
                ),
                latitude: hospital.latitude,
                longitude: hospital.longitude,
                name: hospital.name,
                address: hospital.address,
                place: hospital,
                trip: Trip()
            )

            stop.tips.append(Tip(value: 10.00, type: .credit))

            return stop

        case .Bank:
            return Stop(
                arrival: Date.make(
                    month: 1,
                    day: 1,
                    year: 2026,
                    hour: 14,
                    minute: 15
                ),
                departure: Date.make(
                    month: 1,
                    day: 1,
                    year: 2026,
                    hour: 14,
                    minute: 20
                ),
                latitude: bank.latitude,
                longitude: bank.latitude,
                name: bank.name,
                address: bank.address,
                place: bank,
                trip: Trip()
            )

        case .House:
            let stop = Stop(
                arrival: Date.make(
                    month: 1,
                    day: 1,
                    year: 2026,
                    hour: 14,
                    minute: 35
                ),
                departure: Date.make(
                    month: 1,
                    day: 1,
                    year: 2026,
                    hour: 14,
                    minute: 37
                ),
                latitude: 30.194089129052117,
                longitude: -92.0231818298789,
                address: "501 Beverly Dr",
                notes: "Awesome Christmas lights!",
                trip: Trip()
            )

            stop.tips.append(Tip(value: 5.00, type: .cash))

            return stop

        case .Apple:
            return Stop(
                arrival: Date.make(month: 12, day: 25, year: 2025, hour: 8),
                departure: Date.make(month: 12, day: 25, year: 2025, hour: 9),
                latitude: PreviewPlaces.Apple.place.latitude,
                longitude: PreviewPlaces.Apple.place.longitude,
                address: PreviewPlaces.Apple.place.address,
                trip: Trip()
            )
        }
    }

    static var stops: [Stop] {
        allCases.map(\.stop)
    }
}
