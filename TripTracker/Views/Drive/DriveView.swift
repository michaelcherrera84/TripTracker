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

    @Query var companies: [Company]

    @State private var isDriving = false
    @State private var isStopped = false
    @State private var showDeliveryModeSheet = false

    @State private var isDelivery: Bool
    @State private var company: Company?
    @State private var showCompanySheet = false

    init() {
        let isDefaultDelivery = UserDefaults.standard.bool(forKey: "defaultDeliveryMode")
        _isDelivery = State(initialValue: isDefaultDelivery)
    }

    var body: some View {
        VStack {
            DriveMapView(showDeliveryModeSheet: $showDeliveryModeSheet)

            if isDriving {
                CurrentTripDataView(company: $company)
            }

            DriveButtonsView(
                isDriving: $isDriving,
                deliveryMode: $isDelivery,
                company: $company
            )
            .onChange(of: locationManager.currentLocation) { _, newLocation in
                tripManager.locationDidChange(newLocation, context: modelContext)
            }
        }
        .padding(.top, 1)
        .sheet(isPresented: $showDeliveryModeSheet) {
            List {
                Toggle(isOn: $isDelivery) {
                    Text("Delivery Mode")
                        .fontWeight(.semibold)
                }
                .toggleStyle(.switch)

                HStack {
                    Button(company?.name ?? "Choose a Company...") {
                        showCompanySheet = true
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.blue)

                    Spacer()

                    if company != nil {
                        Button {
                            company = nil
                        } label: {
                            Image(systemName: "x.circle.fill")
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.blue)
                    }
                }
            }
            .presentationDetents([.height(200)])
            .presentationDragIndicator(.visible)
            .presentationBackground(.background)
            .sheet(isPresented: $showCompanySheet) {
                NavigationStack {
                    List(companies, id: \.self, selection: $company) { company in
                        Text(company.name)
                    }
                    .onChange(of: company) {
                        showCompanySheet = false
                    }
                    .toolbar {
                        ToolbarItem {
                            Button("Cancel", role: .destructive) {
                                showCompanySheet = false
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Company.self,
        Trip.self,
        configurations: config
    )

    let testCompany = PreviewCompany.make()
    container.mainContext.insert(testCompany)

    return DriveView()
        .modelContainer(container)
        .environment(LocationManager())
        .environment(TripManager())
}
