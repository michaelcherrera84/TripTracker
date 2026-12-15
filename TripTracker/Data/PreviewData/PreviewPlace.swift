//
//  PreviewPlace.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/8/26.
//

import Foundation

enum PreviewPlace {
    static func make() -> Place {
        return Place(
            name: "Apple",
            address: "1 Infinite Loop, Cupertino, CA",
            latitude: 37.33246641,
            longitude: -122.0312186
        )
    }
}
