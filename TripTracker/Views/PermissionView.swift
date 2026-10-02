//
//  PermissionView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import SwiftUI

struct PermissionView: View {
    @Environment(LocationManager.self)
        private var locationManager

        var body: some View {

            VStack(spacing: 30) {

                Text("TripTracker")
                    .font(.largeTitle)

                Text("TripTracker uses your location to automatically record your trips.")

                Button("Continue") {
                    locationManager.requestWhenInUse()
                }
            }
            .padding()
        }
}

#Preview {
    PermissionView()
        .environment(LocationManager())
}
