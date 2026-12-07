//
//  CompletedTripEditView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/1/26.
//

import SwiftUI

struct CompletedTripEditView: View {
    @Bindable var trip: Trip
    @Binding var editTarget: TripEditTarget?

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
                            set: { trip.startName = $0.isEmpty ? nil : $0 }
                        )
                    )
                    TextField(
                        "Address",
                        text: Binding(
                            get: { trip.startAddress ?? "" },
                            set: { trip.startAddress = $0.isEmpty ? nil : $0 }
                        )
                    )
                }

                Section("End Location") {
                    TextField(
                        "Name",
                        text: Binding(
                            get: { trip.endName ?? "" },
                            set: { trip.endName = $0.isEmpty ? nil : $0 }
                        )
                    )
                    TextField(
                        "Address",
                        text: Binding(
                            get: { trip.endAddress ?? "" },
                            set: { trip.endAddress = $0.isEmpty ? nil : $0 }
                        )
                    )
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
    CompletedTripEditView(
        trip: PreviewTrip.make(),
        editTarget: .constant(nil)
    )
}
