//
//  SettingsView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/10/26.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("defaultDeliveryMode") private var defaultDeliveryMode = false

    @State private var showDeliveryModeAlert = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink(
                        "Manage Companies",
                        destination: CompanyManagementView()
                    )
                    NavigationLink(
                        "Manage Frequent Locations",
                        destination: PlaceManagementView()
                    )
                }

                Section {
                    Toggle(isOn: $defaultDeliveryMode) {
                        Text("Default Delivery Mode")
                    }
                    .toggleStyle(.switch)
                    .onChange(of: defaultDeliveryMode) {
                        showDeliveryModeAlert = true
                    }
                    .alert("", isPresented: $showDeliveryModeAlert) {
                    } message: {
                        Text("Changes will take effect on app restart.\n\nDelivery mode can still be changed for each individual trip.")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
