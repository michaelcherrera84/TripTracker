//
//  AddEditPlaceView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/11/26.
//

import MapKit
import SwiftData
import SwiftUI

struct AddEditPlaceView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var place: Place?

    @State private var placeName: String
    @State private var placeAddress: String
    @State private var placeNotes: String

    @State private var errorMessage: String = ""
    @State private var showError = false

    init(place: Place? = nil) {
        self.place = place
        _placeName = State(initialValue: place?.name ?? "")
        _placeAddress = State(initialValue: place?.address ?? "")
        _placeNotes = State(initialValue: place?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Divider()

            if let editPlace = place {
                let coordinate = CLLocationCoordinate2D(
                    latitude: editPlace.latitude,
                    longitude: editPlace.longitude
                )

                Map(
                    initialPosition: .region(
                        MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(
                                latitudeDelta: 0.05,
                                longitudeDelta: 0.05
                            )
                        )
                    )
                ) {
                    Marker(editPlace.name, coordinate: coordinate)
                }
            }

            Form {
                FormField("Name") {
                    TextField("Required", text: $placeName)
                        .padding(.leading, 10)
                }

                FormField("Address") {
                    TextEditorField(
                        text: $placeAddress,
                        placehoder: "Required",
                        height: 75
                    )
                }

                FormField("Notes") {
                    TextEditor(text: $placeNotes)
                        .padding(.leading, 8)
                        .frame(height: 110)
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", role: .confirm) {
                        Task {
                            await save()
                        }
                    }
                    .disabled(
                        placeName.trimmingCharacters(in: .whitespaces).isEmpty
                            || placeAddress.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                    )
                }
            }
            .navigationTitle(place != nil ? "Edit Location" : "Add Location")
        }
        .alert("Location Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func geocode(address: String) async throws
        -> CLLocationCoordinate2D?
    {
        guard let request = MKGeocodingRequest(addressString: address) else {
            return nil
        }

        let mapItems = try await request.mapItems
        return mapItems.first?.location.coordinate
    }

    private func save() async {
        let name = placeName.trimmingCharacters(in: .whitespaces)
        let address = placeAddress.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let notes = placeNotes.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            if let coordinate = try await geocode(address: address) {
                if let place {
                    place.name = name
                    place.address = address
                    place.notes = notes
                    place.latitude = coordinate.latitude
                    place.longitude = coordinate.longitude
                } else {
                    let newPlace = Place(
                        name: name,
                        address: address,
                        notes: notes,
                        latitude: coordinate.latitude,
                        longitude: coordinate.longitude
                    )

                    modelContext.insert(newPlace)
                    try? modelContext.save()
                }

                dismiss()
            } else {
                errorMessage =
                    "A location cannot be established from the address you provided. Please enter a valid address."
                showError = true
                return
            }
        } catch {
            errorMessage =
                "An error occurred while attempting to establish a location from the address you provided. Please confirm your address and try again."
            showError = true
            return
        }
    }
}

#Preview {
    AddEditPlaceView(place: PreviewPlaces.Apple.place)
//    AddEditPlaceView(place: nil)
}
