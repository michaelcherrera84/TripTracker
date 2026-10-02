//
//  AddStopSheetView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/30/26.
//

import CoreLocation
import MapKit
import SwiftData
import SwiftUI

struct AddStopSheetView: View {
    let location: CLLocation
    let trip: Trip
    let deliveryMode: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(TripManager.self) private var tripManager

    @State private var stopName = ""
    @State private var stopAddress = ""
    @State private var stopNotes = ""

    @State private var tip: Decimal?
    @State private var tipType: TipType?

    var body: some View {
        NavigationStack {
            Form {
                Section("Location") {
                    TextField("Name (optional)", text: $stopName)

                    HStack {
                        TextField(
                            stopAddress,
                            text: $stopAddress,
                            axis: .vertical
                        )
                        .task {
                            stopAddress = await getStopAddress()
                        }
                    }
                }

                if deliveryMode {
                    TextField("Tip (optional)", value: $tip, format: .currency(code: "USD"))
                    Picker("Type", selection: $tipType) {
                        ForEach(TipType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notes (optional)") {
                    TextEditor(text: $stopNotes)
                        .frame(height: 110)
                }
            }
            .navigationTitle("Add a Stop")
            .navigationBarTitleDisplayMode(.inline)
            .presentationDetents([.medium, .large])
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Save", role: .confirm) {
                        let stop = Stop(
                            arrival: .now,
                            latitude: location.coordinate.latitude,
                            longitude: location.coordinate.longitude,
                            name: stopName,
                            address: stopAddress,
                            tip: tip,
                            tipType: tipType,
                            notes: stopNotes,
                            trip: trip
                        )

                        try? tripManager.addStop(stop, context: modelContext)

                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel", role: .destructive) {
                        tripManager.isStopped.toggle()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
            }
        }
        .presentationBackground(.windowBackground)
    }

    /// Performs a reverse geocoding lookup for the view’s `location` and returns a human‑readable address string.
    ///
    /// This method uses MapKit’s async reverse geocoding APIs to translate the current
    /// `CLLocation` into an `MKMapItem`, then extracts a formatted address from it.
    ///
    /// - Returns: A `String` containing the full formatted address if one can be resolved,
    ///   or an empty string if reverse geocoding fails or no address is available.
    /// - Important: This function is `async` and should be awaited. It executes on a background
    ///   thread as part of the MapKit geocoding process and resumes on completion.
    /// - Note: The address is derived from `mapItem.address?.fullAddress`. If this field is
    ///   unavailable for the resolved map item, the method returns an empty string.
    /// - SeeAlso: `MKReverseGeocodingRequest`, `MKMapItem`, `CLGeocoder`
    func getStopAddress() async -> String {
        guard let request = MKReverseGeocodingRequest(location: location),
            let mapItem = try? await request.mapItems.first
        else {
            return ""
        }

        return mapItem.address?.fullAddress ?? ""
    }
}
