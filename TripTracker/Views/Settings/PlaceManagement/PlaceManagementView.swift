//
//  PlaceManagementView.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/10/26.
//

import SwiftData
import SwiftUI

struct PlaceManagementView: View {
    @Query(sort: \Place.name) var places: [Place]

    var body: some View {
        NavigationStack {
            List {
                NavigationLink(
                    "Add a new frequent location...",
                    destination: AddEditPlaceView()
                )
                .foregroundStyle(.blue)
                .navigationLinkIndicatorVisibility(.hidden)

                ForEach(places) { place in
                    NavigationLink(destination: AddEditPlaceView(place: place))
                    {
                        VStack(alignment: .leading) {
                            Text(place.name)
                                .fontWeight(.bold)
                            Text(place.address)
                                .lineLimit(1)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Manage Locations")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Place.self,
        configurations: config
    )

    let testPlace = PreviewPlace.make()
    container.mainContext.insert(testPlace)

    return PlaceManagementView()
        .modelContainer(container)
}
