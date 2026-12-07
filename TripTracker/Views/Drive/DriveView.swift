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
    @State private var showDeliveryModeSheet = false

    @State private var isDelivery = true  // Get from settings

    @State private var position: MapCameraPosition = .userLocation(
        fallback: .automatic
    )

    var body: some View {
        VStack {
            Map(position: $position) {
                UserAnnotation()
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .overlay(alignment: .topLeading) {
                if !isDriving {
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

            if isDriving {
                CurrentTripDataView()
            }

            DriveButtonsView(isDriving: $isDriving, deliveryMode: $isDelivery)
                .onChange(of: locationManager.currentLocation) {
                    _,
                    newLocation in
                    guard let location = newLocation else { return }

                    Task { @MainActor in
                        do {
                            try await tripManager.recordLocation(
                                location,
                                context: modelContext
                            )
                        } catch {
                            print(error)
                        }
                    }
                }
        }
        .padding(.top, 1)
        .sheet(isPresented: $showDeliveryModeSheet) {
            VStack {
                Toggle(isOn: $isDelivery) {
                    Text("Delivery Mode")
                        .fontWeight(.semibold)
                }
                .toggleStyle(.switch)
                .padding(.horizontal, 30)
            }
            .presentationDetents([.height(100)])
            .presentationDragIndicator(.visible)
            .presentationBackground(.background)
        }
    }
}

#Preview {
    DriveView()
        .environment(LocationManager())
        .environment(TripManager())
}
