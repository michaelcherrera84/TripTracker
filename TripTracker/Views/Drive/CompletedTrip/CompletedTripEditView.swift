//
//  CompletedTripEditView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/1/26.
//

import SwiftData
import SwiftUI

enum CloseByPlaceSuggestion: String, Identifiable {
    var id: Self { self }
    case start, end
}

struct CompletedTripEditView: View {
    @Bindable var trip: Trip
    @Binding var editTarget: TripEditTarget?

    @Query private var places: [Place]

    @FocusState private var startNameFocused
    @FocusState private var startAddressFocused
    @FocusState private var endNameFocused
    @FocusState private var endAddressFocused

    var searchStartNames: [Place] {
        if let startName = trip.startName {
            return places.filter {
                $0.name.localizedStandardContains(startName)
            }
        } else {
            return []
        }
    }

    var searchStartAddresses: [Place] {
        if let startAddress = trip.startAddress {
            return places.filter {
                $0.address.localizedStandardContains(startAddress)
            }
        } else {
            return []
        }
    }

    var searchEndNames: [Place] {
        if let endName = trip.endName {
            return places.filter { $0.name.localizedStandardContains(endName) }
        } else {
            return []
        }
    }

    var searchEndAddresses: [Place] {
        if let endAddress = trip.endAddress {
            return places.filter {
                $0.address.localizedStandardContains(endAddress)
            }
        } else {
            return []
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Date") {
                    DatePicker(
                        "Start",
                        selection: Binding(
                            get: { trip.startedAt },
                            set: { newDate in
                                trip.startedAt = newDate
                            }
                        ),
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    DatePicker(
                        "End",
                        selection: Binding(
                            get: { trip.endedAt ?? Date.now },
                            set: { newDate in
                                trip.endedAt = newDate
                            }
                        )
                    )
                }

                Section("Total Miles") {
                    TextField(
                        "Miles",
                        text: Binding(
                            get: {
                                trip.totalDistance == 0
                                    ? ""
                                    : String(
                                        trip.totalMiles.formatted(
                                            .number.precision(
                                                .fractionLength(2)
                                            )
                                        )
                                    )
                            },
                            set: { newValue in
                                if let parsedValue = Double(newValue) {
                                    trip.totalDistance = parsedValue * 1609.344
                                } else if newValue.isEmpty {
                                    trip.totalDistance = 0
                                }
                            }
                        )
                    )
                }

                Section("Start Location") {
                    TextField(
                        "Name",
                        text: Binding(
                            get: { trip.startName ?? "" },
                            set: {
                                trip.startName = $0.isEmpty ? nil : $0
                                trip.startPlace = nil
                            }
                        )
                    )
                    .focused($startNameFocused)

                    ZStack {
                        VStack {
                            TextField(
                                "Address",
                                text: Binding(
                                    get: { trip.startAddress ?? "" },
                                    set: {
                                        trip.startAddress =
                                            $0.isEmpty ? nil : $0
                                        trip.startPlace = nil
                                    }
                                ),
                                axis: .vertical
                            )
                            .focused($startAddressFocused)

                            if trip.startAddress != nil
                                && trip.startPlace == nil
                                && searchStartAddresses.count > 0
                                && startAddressFocused
                            {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Frequent Location")
                                        .font(.caption)

                                    ForEach(searchStartAddresses) { place in
                                        Button {
                                            trip.startPlace = place
                                            trip.startName = place.name
                                            trip.startAddress = place.address
                                        } label: {
                                            Text(place.name)
                                                .padding(.horizontal, 10)
                                                .foregroundStyle(.blue)
                                                .frame(
                                                    maxWidth: .infinity,
                                                    maxHeight: .infinity,
                                                    alignment: .leading
                                                )
                                        }
                                        .buttonStyle(.plain)

                                        if place.id
                                            != searchStartAddresses.last?.id
                                        {
                                            Divider()
                                        }
                                    }
                                }
                                .background(.background)
                            }
                        }

                        if trip.startName != nil && trip.startPlace == nil
                            && searchStartNames.count > 0 && startNameFocused
                        {
                            VStack(alignment: .leading) {
                                Text("Frequent Location")
                                    .font(.caption)

                                ForEach(searchStartNames) { place in
                                    Button {
                                        trip.startPlace = place
                                        trip.startName = place.name
                                        trip.startAddress = place.address
                                    } label: {
                                        Text(place.name)
                                            .padding(.horizontal, 10)
                                            .foregroundStyle(.blue)
                                            .frame(
                                                maxWidth: .infinity,
                                                maxHeight: .infinity,
                                                alignment: .leading
                                            )
                                    }
                                    .buttonStyle(.plain)

                                    if place.id != searchStartNames.last?.id {
                                        Divider()
                                    }
                                }
                            }
                            .background(.background)
                        }
                    }
                }

                Section("End Location") {
                    TextField(
                        "Name",
                        text: Binding(
                            get: { trip.endName ?? "" },
                            set: {
                                trip.endName = $0.isEmpty ? nil : $0
                                trip.endPlace = nil
                            }
                        )
                    )
                    .focused($endNameFocused)

                    TextField(
                        "Address",
                        text: Binding(
                            get: { trip.endAddress ?? "" },
                            set: {
                                trip.endAddress = $0.isEmpty ? nil : $0
                                trip.endPlace = nil
                            }
                        )
                    )
                    .focused($endAddressFocused)
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        editTarget = nil
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
    }
}

#Preview {
    let trip = PreviewTrip.make()

    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Place.self, Trip.self,
        configurations: config
    )

    container.mainContext.insert(PreviewPlace.make())
    container.mainContext.insert(
        Place(
            name: "Apple Test",
            address: "123 Main St",
            latitude: 1.1,
            longitude: 1.1
        )
    )

    return CompletedTripEditView(
        trip: trip,
        editTarget: .constant(nil)
    )
    .modelContainer(container)
}
