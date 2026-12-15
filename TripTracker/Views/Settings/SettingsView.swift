//
//  SettingsView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/10/26.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("defaultDeliveryMode") private var defaultDeliveryMode = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("Manage Companies", destination: CompanyManagementView())
                    NavigationLink("Manage Frequent Locations", destination: PlaceManagementView())
                }

                Section {
                    Toggle(isOn: $defaultDeliveryMode) {
                        Text("Default Delivery Mode")
                    }
                    .toggleStyle(.switch)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
