//
//  PreviewContainer.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/15/26.
//

import Foundation
import SwiftData

struct PreviewContainer {
    static var container: ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(
            for: Trip.self,
            Company.self,
            Place.self,
            Stop.self,
            LocationPoint.self,
            configurations: config
        )

        for place in PreviewPlaces.places {
            container.mainContext.insert(place)
        }

        for trip in PreviewTrips.trips {
            container.mainContext.insert(trip)
        }

        for company in PreviewCompanies.companies {
            container.mainContext.insert(company)
        }

        return container
    }
}
