//
//  RootView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import CoreLocation
import SwiftUI

struct RootView: View {
    @Environment(LocationManager.self) private var locationManager

    var body: some View {
        switch locationManager.authorizationStatus {
        case .notDetermined: PermissionView()
        case .authorizedWhenInUse, .authorizedAlways: MainTabView()
        case .denied, .restricted: PermissionView() // Replace this
        @unknown default:
            Text("Unknown authorization state")
        }
    }
}

#Preview {
    RootView()
        .environment(LocationManager())
        .environment(TripManager())
}
