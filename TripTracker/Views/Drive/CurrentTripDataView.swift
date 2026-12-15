//
//  CurrentTripDataView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import SwiftUI

struct CurrentTripDataView: View {
    @Environment(TripManager.self) private var tripManager

    @Binding var company: Company?

    @State private var selected = 0

    private var headingText: String {
        if let name = company?.name, !name.isEmpty {
            return "Driving for \(name)"
        }
        return "This Drive"
    }

    var body: some View {
        if let trip = tripManager.currentTrip {
            VStack {
                Text(headingText)
                .font(.title3)
                .fontWeight(.bold)
                .padding(.top, 5)

                VStack {
                    Picker("This Drive", selection: $selected) {
                        Text("Current").tag(0)
                        Text("Total").tag(1)
                    }
                    .pickerStyle(.segmented)

                    TabView(selection: $selected) {
                        HStack {
                            HStack(alignment: .firstTextBaseline) {
                                Text(
                                    tripManager.legMiles,
                                    format: .number.precision(
                                        .fractionLength(1)
                                    )
                                )
                                .font(.title.bold())

                                Text("mi")
                                    .font(.footnote)
                            }
                            .frame(maxWidth: .infinity)

                            Divider()

                            HStack {
                                TimelineView(.periodic(from: .now, by: 1)) {
                                    _ in
                                    let totalSeconds = Int(trip.legDuration)
                                    let hours = totalSeconds / 3600
                                    let minutes = (totalSeconds % 3600) / 60
                                    let seconds = totalSeconds % 60

                                    HStack(
                                        alignment: .firstTextBaseline,
                                        spacing: 4
                                    ) {
                                        if hours > 0 {
                                            Text("\(hours)")
                                                .font(.title.bold())
                                            Text("h")
                                                .font(.footnote)
                                        }

                                        if minutes > 0 || hours > 0 {
                                            Text("\(minutes)")
                                                .font(.title.bold())
                                            Text("m")
                                                .font(.footnote)
                                        }

                                        if hours == 0 && minutes == 0 {
                                            Text("\(seconds)")
                                                .font(.title.bold())
                                            Text("s")
                                                .font(.footnote)
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }.tag(0)

                        HStack {
                            HStack(alignment: .firstTextBaseline) {
                                Text(
                                    trip.totalMiles,
                                    format: .number.precision(
                                        .fractionLength(1)
                                    )
                                )
                                .font(.title.bold())

                                Text("mi")
                                    .font(.footnote)
                            }
                            .frame(maxWidth: .infinity)

                            Divider()

                            HStack {
                                TimelineView(.periodic(from: .now, by: 1)) {
                                    _ in
                                    let totalSeconds = Int(trip.duration)
                                    let hours = totalSeconds / 3600
                                    let minutes = (totalSeconds % 3600) / 60
                                    let seconds = totalSeconds % 60

                                    HStack(
                                        alignment: .firstTextBaseline,
                                        spacing: 4
                                    ) {
                                        if hours > 0 {
                                            Text("\(hours)")
                                                .font(.title.bold())
                                            Text("h")
                                                .font(.footnote)
                                        }

                                        if minutes > 0 || hours > 0 {
                                            Text("\(minutes)")
                                                .font(.title.bold())
                                            Text("m")
                                                .font(.footnote)
                                        }

                                        if hours == 0 && minutes == 0 {
                                            Text("\(seconds)")
                                                .font(.title.bold())
                                            Text("s")
                                                .font(.footnote)
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)

                            Divider()

                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text(trip.stops.count.formatted())
                                    .font(.title.bold())
                                Text("stops")
                                    .font(.footnote)
                            }
                            .frame(maxWidth: .infinity)

                        }.tag(1)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
                .padding()
                .background(
                    Rectangle()
                        .fill(
                            Color(.secondarySystemBackground).shadow(
                                .inner(
                                    color: .black.opacity(0.20),
                                    radius: 2,
                                    x: 1,
                                    y: 1
                                )
                            )
                        )
                )
            }
            .frame(maxHeight: 175)
        }
    }
}

#Preview {
    let tripManager = TripManager()
    tripManager.currentTrip = PreviewTrip.make()
//    tripManager.currentTrip?.company = PreviewCompany.make()

    return CurrentTripDataView(company: .constant(PreviewCompany.make()))
        .environment(tripManager)
}
