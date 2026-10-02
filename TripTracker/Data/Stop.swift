//
//  Stop.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import Foundation
import SwiftData

enum TipType: String, CaseIterable {
    case credit = "Credit"
    case cash = "Cash"
}

@Model
class Stop {
    var arrival: Date
    var departure: Date?

    var latitude: Double
    var longitude: Double

    var name: String?
    var address: String?
    var tip: Decimal?
    var tipTypeRawValue: String?
    var tipType: TipType? {
        get {
            guard let tipTypeRawValue else { return nil }
            return TipType(rawValue: tipTypeRawValue)
        }
        set {
            tipTypeRawValue = newValue?.rawValue
        }
    }
    var notes: String?

    var trip: Trip

    init(
        arrival: Date,
        departure: Date? = nil,
        latitude: Double,
        longitude: Double,
        name: String? = nil,
        address: String? = nil,
        tip: Decimal? = nil,
        tipType: TipType? = nil,
        notes: String? = nil,
        trip: Trip
    ) {
        self.arrival = arrival
        self.departure = departure
        self.latitude = latitude
        self.longitude = longitude
        self.name = name
        self.address = address
        self.tip = tip
        self.tipTypeRawValue = tipType?.rawValue
        self.notes = notes
        self.trip = trip
    }
}
