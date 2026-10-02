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

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(locationManager)
                .environment(tripManager)
        }
        .modelContainer(for: [Trip.self, Stop.self, LocationPoint.self])
    }
}
