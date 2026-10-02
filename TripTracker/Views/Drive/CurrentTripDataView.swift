//
//  CurrentTripDataView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import SwiftUI

struct CurrentTripDataView: View {
    @Environment(TripManager.self) private var tripManager

    @State private var selected = 0

    var body: some View {
        if let trip = tripManager.currentTrip {
            VStack {
                Text("This Drive")
                    .font(.title3)
                    .fontWeight(.bold)
                    .padding(.top, 5)

                //                VStack(alignment: .leading) {
                //                    Text("Distance")
                //                        .font(.headline)
                //                        .foregroundStyle(.gray)
                //                    HStack {
                //                        VStack(alignment: .leading) {
                //                            Text("Current:")
                //                            Text("Total:")
                //                        }
                //                        .fontWeight(.semibold)
                //
                //                        Spacer()
                //
                //                        VStack(alignment: .trailing) {
                //                            Text(
                //                                "\(tripManager.legMiles, format: .number.precision(.fractionLength(1))) mi"
                //                            )
                //                            Text(
                //                                "\(trip.totalMiles, format: .number.precision(.fractionLength(1))) mi"
                //                            )
                //                        }
                //                    }
                //
                //                    Divider()
                //
                //                    Text("Time")
                //                        .font(.headline)
                //                        .foregroundStyle(.gray)
                //                    HStack {
                //                        VStack(alignment: .leading) {
                //                            Text("Current:")
                //                            Text("Total:")
                //                        }
                //                        .fontWeight(.semibold)
                //
                //                        Spacer()
                //
                //                        VStack(alignment: .trailing) {
                //                            TimelineView(.periodic(from: .now, by: 1)) { _ in
                //                                Text(
                //                                    Duration.seconds(trip.legDuration)
                //                                        < .seconds(60)
                //                                        ? Duration.seconds(trip.legDuration)
                //                                            .formatted(
                //                                                .units(
                //                                                    allowed: [
                //                                                        .hours, .minutes,
                //                                                        .seconds,
                //                                                    ],
                //                                                    width: .abbreviated
                //                                                )
                //                                            )
                //                                        : Duration.seconds(trip.legDuration)
                //                                            .formatted(
                //                                                .units(
                //                                                    allowed: [
                //                                                        .hours, .minutes,
                //                                                    ],
                //                                                    width: .abbreviated
                //                                                )
                //                                            )
                //                                )
                //                            }
                //
                //                            TimelineView(.periodic(from: .now, by: 1)) { _ in
                //                                Text(
                //                                    Duration.seconds(trip.duration)
                //                                        < .seconds(60)
                //                                        ? Duration.seconds(trip.duration)
                //                                            .formatted(
                //                                                .units(
                //                                                    allowed: [
                //                                                        .hours, .minutes,
                //                                                        .seconds,
                //                                                    ],
                //                                                    width: .abbreviated
                //                                                )
                //                                            )
                //                                        : Duration.seconds(trip.duration)
                //                                            .formatted(
                //                                                .units(
                //                                                    allowed: [
                //                                                        .hours, .minutes,
                //                                                    ],
                //                                                    width: .abbreviated
                //                                                )
                //                                            )
                //                                )
                //                            }
                //                        }
                //                    }
                //
                //                    Divider()
                //
                //                    HStack {
                //                        VStack(alignment: .leading) {
                //                            Text(" ")
                //                            Text("Stops:")
                //                        }
                //                        .fontWeight(.semibold)
                //
                //                        Spacer()
                //
                //                        VStack(alignment: .trailing) {
                //                            Text(" ")
                //                            Text("\(trip.stops.count)")
                //                        }
                //                    }
                //
                //                    Divider()
                //                }
                //                Spacer()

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
                            }
                            .frame(maxWidth: .infinity)

                            Divider()

                            HStack {
                                TimelineView(.periodic(from: .now, by: 1)) { _ in
                                    let totalSeconds = Int(trip.legDuration)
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

                                        if hours == 0 && minutes == 0 {
                                            Text("\(seconds)")
                                                .font(.title.bold())
                                            Text("s")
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
                            }
                            .frame(maxWidth: .infinity)

                            Divider()

                            HStack {
                                TimelineView(.periodic(from: .now, by: 1)) { _ in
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

                                        if hours == 0 && minutes == 0 {
                                            Text("\(seconds)")
                                                .font(.title.bold())
                                            Text("s")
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
    CurrentTripDataView()
        .environment(TripManager())
}
