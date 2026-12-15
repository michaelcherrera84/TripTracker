//
//  TripTrackerApp.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/23/26.
//

import CoreLocation
import SwiftData
import SwiftUI

@main
struct TripTrackerApp: App {
    @State private var locationManager = LocationManager()
    @State private var tripManager = TripManager()

    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(
                for: Trip.self,
                Stop.self,
                LocationPoint.self,
                Place.self
            )
            // Prints the exact file path to default.store
            if let url = container.configurations.first?.url {
                print("SwiftData DB Path: \(url.path())")
            }
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }

        do {
            try container.mainContext.delete(model: Company.self)
//            try container.mainContext.save()
//            container.mainContext.insert(PreviewCompany.make())
        } catch {
            print("Failed to delete all records: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(locationManager)
                .environment(tripManager)
        }
        .modelContainer(container)
    }
}
