//
//  CompletedTripSheetView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 9/27/26.
//

import SwiftUI

enum TripEditTarget: Identifiable {
    case start
    case stop(Stop)
    case end

    var id: String {
        switch self {
        case .start:
            "start"
        case .stop(let stop):
            "stop-\(stop.id)"
        case .end:
            "end"
        }
    }
}

struct CompletedTripSheetView: View {
    @Environment(TripManager.self) private var tripManager
    @Environment(LocationManager.self) private var locationManager

    @Binding var isDriving: Bool
    @Binding var isCompletedSheetPresented: Bool

    @State private var editTarget: TripEditTarget?

    var body: some View {
        NavigationStack {
            VStack {
                if let trip = tripManager.currentTrip {
                    if let company = trip.company {
                        Text("\(company.name) Trip")
                            .font(.title2)
                    }

                    Divider()
                    
                    HStack {
                        HStack(alignment: .firstTextBaseline) {
                            Text(
                                trip.totalMiles,
                                format: .number.precision(
                                    .fractionLength(1)
                                )
                            )
                            .font(.title.bold())

                            Text("miles")
                        }
                        .frame(maxWidth: .infinity)

                        Divider()

                        HStack {
                            let totalSeconds = Int(trip.duration)
                            let hours = totalSeconds / 3600
                            let minutes = (totalSeconds % 3600) / 60
                            let seconds = totalSeconds % 60

                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                if hours > 0 {
                                    Text("\(hours)")
                                        .font(.title.bold())
                                    Text("h")
                                }

                                if minutes > 0 || hours > 0 {
                                    Text("\(minutes)")
                                        .font(.title.bold())
                                    Text("m")
                                }

                                if seconds > 0 {
                                    Text("\(seconds)")
                                        .font(.title.bold())
                                    Text("s")
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .frame(maxHeight: 75)
                    .sheet(item: $editTarget) { target in
                        switch target {
                        case .start:
                            CompletedTripEditView(
                                trip: trip,
                                editTarget: $editTarget
                            )

                        case .stop(let stop):
                            //                            EditStopView(stop: stop)
                            NavigationStack {
                                VStack {
                                    Text(stop.arrival.formatted())
                                }
                                .toolbar {
                                    ToolbarItem(placement: .cancellationAction)
                                    {
                                        Button("Cancel", role: .destructive) {
                                            editTarget = nil
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .tint(.red)
                                    }
                                }
                            }
                        case .end:
                            CompletedTripEditView(
                                trip: trip,
                                editTarget: $editTarget
                            )
                        }
                    }

                    Divider()

                    HStack {
                        HStack {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text(trip.stops.count.formatted())
                                    .font(.title.bold())
                                Text("stops")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .frame(maxWidth: .infinity, maxHeight: 75)

                        if trip.deliveryMode {
                            Divider()

                            HStack(alignment: .firstTextBaseline) {
                                Text(
                                    trip.totalTips,
                                    format: .currency(code: "USD")
                                )
                                .font(.title.bold())
                                Text("tips")
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: 75)

                    Divider()

                    List {
                        Button {
                            editTarget = .start
                        } label: {
                            HStack {
                                Text("Start")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: 45)

                                Divider()

                                Text(trip.startName ?? trip.startAddress ?? "")
                            }
                        }

                        ForEach(
                            Array(trip.stops.enumerated()),
                            id: \.element.id
                        ) { index, stop in
                            Button {
                                editTarget = .stop(stop)
                            } label: {
                                HStack {
                                    Text("\(index + 1)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .frame(maxWidth: 45)

                                    Divider()

                                    Text(stop.name ?? stop.address ?? "")
                                }
                            }
                        }

                        Button {
                            editTarget = .end
                        } label: {
                            HStack {
                                Text("End")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: 45)

                                Divider()

                                Text(trip.endName ?? trip.endAddress ?? "")
                            }
                        }
                    }
                    .listStyle(.grouped)
                }

                Spacer()
            }
            .padding(.top)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", role: .confirm) {
                        tripManager.resetTrip()
                        isCompletedSheetPresented = false
                        isDriving = false
                    }
                    .buttonStyle(.borderedProminent)
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .destructive) {
                        locationManager.startTracking()
                        isCompletedSheetPresented = false
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
            }
        }
    }
}

#Preview {
    let tripManager = TripManager()
    tripManager.currentTrip = PreviewTrips.HospitalStop.trip

    return CompletedTripSheetView(
        isDriving: .constant(true),
        isCompletedSheetPresented: .constant(true)
    )
    .environment(tripManager)
    .environment(LocationManager())
}
