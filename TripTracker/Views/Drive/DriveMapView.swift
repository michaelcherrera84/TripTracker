//
//  MapView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/9/26.
//

import MapKit
import SwiftUI

struct DriveMapView: View {
    @Environment(TripManager.self) private var tripManager

    @Binding var showDeliveryModeSheet: Bool

    @State private var position: MapCameraPosition = .userLocation(
        followsHeading: true,
        fallback: .automatic
    )

    var body: some View {
        Map(position: $position) {
            UserAnnotation()

            if let trip = tripManager.currentTrip {
                let coordinates = trip.coordinates

                if coordinates.count > 1 {
                    MapPolyline(coordinates: coordinates)
                        .stroke(
                            .blue,
                            style: StrokeStyle(
                                lineWidth: 5,
                                lineCap: .round,
                                lineJoin: .round
                            )
                        )
                }

                if let start = coordinates.first {
                    Marker("Start", coordinate: start)
                        .tint(.green)
                }
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .overlay(alignment: .topLeading) {
            Button {
                showDeliveryModeSheet = true
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .padding(5)
                    .background(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            }
            .padding()
        }
    }
}

#Preview {
    DriveMapView(showDeliveryModeSheet: .constant(false))
        .environment(TripManager())
}
