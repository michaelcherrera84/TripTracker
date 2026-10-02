//
//  CompletedTripSheetView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 9/27/26.
//

import SwiftUI

struct CompletedTripSheetView: View {
    @Environment(TripManager.self) private var tripManager

    @Binding var isDriving: Bool
    @Binding var isCompletedSheetPresented: Bool

    var body: some View {
        NavigationStack {
            VStack {
                if let trip = tripManager.currentTrip {

                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Save", role: .confirm) {
                        tripManager.resetTrip()
                        isCompletedSheetPresented = false
                        isDriving = false
                    }
                    .buttonStyle(.borderedProminent)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel", role: .destructive) {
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
    CompletedTripSheetView(
        isDriving: .constant(true),
        isCompletedSheetPresented: .constant(true)
    )
    .environment(TripManager())
}
