//
//  DriveButtons.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/23/26.
//

import SwiftData
import SwiftUI

struct DriveButtonsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(TripManager.self) private var tripManager
    @Environment(LocationManager.self) private var locationManager

    @Binding var isDriving: Bool
    @Binding var deliveryMode: Bool
    @Binding var company: Company?

    @State private var isStopSheetPresented = false
    @State private var isCompletedSheetPresented = false

    var body: some View {
        VStack {
            if !isDriving {
                Button {
                    withAnimation {
                        isDriving = true
                        try? tripManager.startTrip(
                            using: modelContext,
                            deliveryMode: deliveryMode,
                            company: company
                        )
                        locationManager.startTracking()
                    }
                } label: {
                    Text("Start Driving")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .glassEffect(
                            .clear.tint(.green).interactive(),
                            in: .rect(cornerRadius: 10)
                        )
                }
                .padding()
            } else {
                HStack {
                    Button {
                        if !tripManager.isStopped {
                            tripManager.isStopped = true
                            isStopSheetPresented = true
                        } else {
                            try? tripManager.continueDrive(using: modelContext)
                        }
                    } label: {
                        Text(
                            tripManager.isStopped
                                ? "Continue Drive" : "Add Stop"
                        )
                        .frame(maxWidth: .infinity)
                        .padding()
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .glassEffect(
                            .clear.tint(tripManager.isStopped ? .green : .red)
                                .interactive(),
                            in: .rect(cornerRadius: 10)
                        )
                    }
                    .padding([.leading, .top, .bottom])

                    Button {
                        withAnimation(.easeInOut) {
                            Task {
                                try? await tripManager.endTrip(
                                    using: modelContext,
                                    deliveryMode: deliveryMode,
                                    company: company
                                )
                            }
                            locationManager.stopTracking()
                            isCompletedSheetPresented = true
                        }
                    } label: {
                        Text("End Drive")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .glassEffect(
                                .clear.tint(.black).interactive(),
                                in: .rect(cornerRadius: 10)
                            )
                            .overlay {
                                if colorScheme == .dark {
                                    RoundedRectangle(
                                        cornerRadius: 10,
                                        style: .continuous
                                    )
                                    .inset(by: 1)
                                    .stroke(.white, lineWidth: 1)
                                }
                            }
                    }
                    .padding([.trailing, .top, .bottom])
                }
                .sheet(isPresented: $isStopSheetPresented) {
                    if let location = locationManager.currentLocation,
                        let trip = tripManager.currentTrip
                    {
                        AddStopSheetView(
                            location: location,
                            trip: trip,
                            deliveryMode: deliveryMode,
                            company: company
                        )
                        .presentationDetents([.large])
                    }
                }
            }
        }
        .sheet(isPresented: $isCompletedSheetPresented) {
            if tripManager.currentTrip != nil {
                CompletedTripSheetView(
                    isDriving: $isDriving,
                    isCompletedSheetPresented: $isCompletedSheetPresented
                )
            }
        }
    }
}

#Preview {
    DriveButtonsView(
        isDriving: .constant(false),
        deliveryMode: .constant(true),
        company: .constant(PreviewCompanies.DoorDash.company)
    )
    .environment(TripManager())
    .environment(LocationManager())
}
