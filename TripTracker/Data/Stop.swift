//
//  Stop.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import Foundation
import SwiftData

enum TipType: String, Codable, CaseIterable {
    case credit = "Credit"
    case cash = "Cash"
}

struct Tip: Codable, Identifiable {
    var id = UUID()
    var value: Decimal
    var type: TipType

    enum CodingKeys: String, CodingKey {
        case id, value, type
    }
}

@Model
class Stop {
    var arrival: Date
    var departure: Date?

    var latitude: Double
    var longitude: Double

    var name: String?
    var address: String?
    var place: Place?

    var rating: Int?
    var notes: String?

    @Attribute
    private var tipsData: Data = Data()
    var tips: [Tip] {
        get {
            (try? JSONDecoder().decode([Tip].self, from: tipsData)) ?? []
        }
        set {
            tipsData = (try? JSONEncoder().encode(newValue)) ?? Data()
        }
    }

    var trip: Trip

    init(
        arrival: Date,
        departure: Date? = nil,
        latitude: Double,
        longitude: Double,
        name: String? = nil,
        address: String? = nil,
        place: Place? = nil,
        rating: Int? = nil,
        notes: String? = nil,
        trip: Trip
    ) {
        self.arrival = arrival
        self.departure = departure
        self.latitude = latitude
        self.longitude = longitude
        self.name = name
        self.address = address
        self.place = place
        self.rating = rating
        self.notes = notes
        self.trip = trip
    }
}
