//
//  ContentView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/23/26.
//

import SwiftData
import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Drive", systemImage: "steeringwheel") {
                DriveView()
            }

            Tab("Trips", systemImage: "road.lanes.curved.left") {

            }

            Tab("Reports", systemImage: "document.on.document") {

            }

            Tab("Settings", systemImage: "gear") {
                SettingsView()
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Company.self,
        Trip.self,
        Place.self,
        configurations: config
    )

    let testCompany = PreviewCompany.make()
    container.mainContext.insert(testCompany)

    let testPlace = PreviewPlace.make()
    container.mainContext.insert(testPlace)

    return MainTabView()
        .modelContainer(container)
        .environment(LocationManager())
        .environment(TripManager())
}
