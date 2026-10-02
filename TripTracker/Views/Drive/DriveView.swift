//
//  DriveView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/23/26.
//

import CoreLocation
import MapKit
import SwiftData
import SwiftUI

struct DriveView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(LocationManager.self) private var locationManager
    @Environment(TripManager.self) private var tripManager

    @State private var isDriving = false
    @State private var isStopped = false
    @State private var isDelivery = false

    @State private var position: MapCameraPosition = .userLocation(
        fallback: .automatic
    )

    var body: some View {
        VStack {
            if !isDriving {
                Toggle(isOn: $isDelivery) {
                    Text("Delivery Mode")
                        .fontWeight(.semibold)
                }
                .toggleStyle(.switch)
                .padding(.horizontal)
                .padding(.vertical, 10)
                .overlay(
                    Rectangle()
                        .frame(height: 2),
                    alignment: .bottom
                )
            }

            Map(position: $position) {
                UserAnnotation()
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }

            if isDriving {
                CurrentTripDataView()
            }

            DriveButtonsView(isDriving: $isDriving, deliveryMode: $isDelivery)
                .onChange(of: locationManager.currentLocation) {
                    _,
                    newLocation in
                    guard let location = newLocation else { return }

                    do {
                        try tripManager.recordLocation(
                            location,
                            context: modelContext
                        )
                    } catch {
                        print(error)
                    }
                }
        }
        .padding(.top, 1)
    }
}

#Preview {
    DriveView()
        .environment(LocationManager())
        .environment(TripManager())
}
