//
//  ContentView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/23/26.
//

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

            }
        }
    }
}

#Preview {
    MainTabView()
        .environment(LocationManager())
        .environment(TripManager())
}
