//
//  TripManager.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import CoreLocation
import Foundation
import MapKit
import SwiftData

@Observable
@MainActor
class TripManager {

    var currentTrip: Trip?
    private var lastLocation: CLLocation?
    private var lastStop: Stop?
    private var currentLegDistance = 0.0
    private var locationSequence = 0
    var isStopped = false

    var legMiles: Double {
        return currentLegDistance / 1609.344
    }

    /// Starts a new trip and persists it to the provided SwiftData model context.
    ///
    /// This method:
    /// - Creates a new `Trip` instance with default values (e.g., `startedAt` set by the model).
    /// - Inserts the trip into the given `ModelContext`.
    /// - Saves the context to persist the new trip.
    /// - Sets `currentTrip` to the newly created trip so subsequent location updates can be recorded.
    ///
    /// - Parameter context: The `ModelContext` used to insert and save the new trip.
    /// - Throws: Rethrows any error encountered while saving the context.
    /// - Important: Call this before recording locations. If a trip is already in progress,
    ///   consider ending it before starting a new one to avoid orphaned data.
    /// - SeeAlso: `endTrip(using:)`, `recordLocation(_:context:)`
    func startTrip(
        using context: ModelContext,
        deliveryMode: Bool,
        company: Company?
    ) throws {
        let trip = Trip()

        trip.deliveryMode = deliveryMode
        trip.company = company

        context.insert(trip)
        try context.save()

        currentTrip = trip
    }

    /// Finalizes the active trip using the last recorded location and saves its completed details.
    ///
    /// Sets the trip's end time, calculates its average speed when the duration is positive,
    /// resolves the ending place or address, and saves the updated trip. If there is no active
    /// trip or no location has been recorded, the method returns without making changes.
    ///
    /// - Parameter context: The SwiftData model context used to find a nearby place and save the trip.
    /// - Throws: Rethrows any error encountered while saving the context.
    func endTrip(
        using context: ModelContext,
        deliveryMode: Bool,
        company: Company?
    ) async throws {
        guard let trip = currentTrip, let location = lastLocation else {
            return
        }

        if trip.deliveryMode != deliveryMode {
            trip.deliveryMode = deliveryMode
        }

        if trip.company != company {
            trip.company = company
        }

        trip.endedAt = .now

        let duration = trip.endedAt!.timeIntervalSince(trip.startedAt)

        if duration > 0 {
            trip.averageSpeed = trip.totalDistance / duration
        }

        if let closestPlace = findClosestPlace(
            to: location,
            context: context
        ) {
            trip.endName = closestPlace.name
            trip.endAddress = closestPlace.address
        } else {
            trip.endAddress = await getFullAddress(location)
        }

        try context.save()
    }

    /// Resets the in-memory trip tracking state without persisting changes.
    ///
    /// This method:
    /// - Clears the active trip reference (`currentTrip`) so subsequent recording calls are ignored.
    /// - Discards the last recorded stop (`lastStop`) and last known location (`lastLocation`).
    /// - Resets the incremental location sequence counter to zero (`locationSequence`).
    /// - Note: It does not modify or delete any persisted data in the SwiftData store. If a trip
    ///   was previously saved, it remains in the database unchanged. Call `endTrip(using:)` to
    ///   properly finalize and persist a trip before resetting if needed.
    /// - SeeAlso: `startTrip(using:deliveryMode:)`, `endTrip(using:)`, `recordLocation(_:context:)`
    func resetTrip() {
        currentTrip = nil
        isStopped = false
        lastStop = nil
        lastLocation = nil
        locationSequence = 0
    }

    /// Records a location for the active trip and persists the updated trip data.
    ///
    /// On the first recorded location, resolves the trip's starting place or address. For each
    /// subsequent location, updates the trip and current leg distances and the maximum speed when
    /// the reported speed is valid. Appends a `LocationPoint` with the location's coordinate and
    /// metadata, then saves the model context. Does nothing if recording is paused or no trip is active.
    ///
    /// - Parameters:
    ///   - location: The location update to record.
    ///   - context: The SwiftData model context used to save the location and trip changes.
    /// - Throws: Rethrows any error encountered while saving the context.
    func recordLocation(_ location: CLLocation, context: ModelContext)
        async throws
    {
        if isStopped { return }
        guard let trip = currentTrip else { return }

        if trip.locationPoints.isEmpty {
            if let closestPlace = findClosestPlace(
                to: location,
                context: context
            ) {
                trip.startName = closestPlace.name
                trip.startAddress = closestPlace.address
            } else {
                trip.startAddress = await getFullAddress(location)
            }
        }

        if let previous = lastLocation {
            let distance = previous.distance(from: location)

            trip.totalDistance += distance
            currentLegDistance += distance

            if location.speed >= 0 {
                trip.maxSpeed = max(trip.maxSpeed, location.speed)
            }
        }

        let point = LocationPoint(
            sequence: locationSequence,
            timestamp: location.timestamp,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            speed: location.speed,
            course: location.course,
            horizontalAccuracy: location.horizontalAccuracy,
            trip: trip
        )

        locationSequence += 1
        lastLocation = location

        trip.locationPoints.append(point)

        try context.save()
    }

    /// Handles a location change from `LocationManager` and records it for the active trip.
    ///
    /// Location changes can be `nil` before the first GPS fix. Persistence errors are
    /// reported here so views only need to forward the change.
    func locationDidChange(_ location: CLLocation?, context: ModelContext) {
        guard let location else { return }

        Task {
            do {
                try await recordLocation(location, context: context)
            } catch {
                print(error)
            }
        }
    }

    /// Adds a stop to the current trip, marks the trip as stopped, and persists the update.
    ///
    /// This method:
    /// - Returns immediately if no trip is active (`currentTrip` is `nil`).
    /// - Sets the trip into a "stopped" state by updating `isStopped`.
    /// - Resets the current leg's distance to zero, preparing for a new driving segment after the stop.
    /// - Appends the provided `Stop` instance to the trip's list of stops.
    /// - Saves the provided `ModelContext` to persist the new stop.
    ///
    /// - Parameters:
    ///   - stop: The `Stop` to add to the active trip.
    ///   - context: The `ModelContext` used to save changes.
    /// - Throws: Rethrows any error encountered while saving the context.
    /// - Important: Call this method only when a trip is in progress. After a stop is added, location recording should be paused until `continueDrive(using:)` is called.
    /// - SeeAlso: `continueDrive(using:)`, `recordLocation(_:context:)`
    func addStop(
        _ stop: Stop,
        context: ModelContext,
        deliveryMode: Bool,
        company: Company?
    ) throws {
        guard let trip = currentTrip else { return }

        if trip.deliveryMode != deliveryMode {
            trip.deliveryMode = deliveryMode
        }

        if trip.company != company {
            trip.company = company
        }

        isStopped = true
        lastStop = stop
        currentLegDistance = 0.0

        trip.stops.append(stop)
        try context.save()
    }

    /// Resumes trip recording after a stop and persists the departure time.
    ///
    /// This method:
    /// - Returns immediately if there is no active stop (`lastStop` is `nil`).
    /// - Marks the trip as not stopped by setting `isStopped` to `false`.
    /// - Updates the last stop's `departure` time to the current date/time.
    /// - Saves the provided `ModelContext` to persist the changes.
    ///
    /// - Parameter context: The `ModelContext` used to save the updated departure time.
    /// - Throws: Rethrows any error encountered while saving the context.
    /// - Important: Call this method to resume recording locations after a stop has been added with `addStop(_:context:)`.
    /// - SeeAlso: `addStop(_:context:)`, `recordLocation(_:context:)`
    func continueDrive(using context: ModelContext) throws {
        guard let stop = lastStop else { return }

        isStopped = false

        stop.departure = .now
        try context.save()
    }

    /// Performs a reverse geocoding lookup for the view’s `location` and returns a human‑readable address string.
    ///
    /// This method uses MapKit’s async reverse geocoding APIs to translate the current
    /// `CLLocation` into an `MKMapItem`, then extracts a formatted address from it.
    ///
    /// - Returns: A `String` containing the full formatted address if one can be resolved,
    ///   or an empty string if reverse geocoding fails or no address is available.
    /// - Important: This function is `async` and should be awaited. It executes on a background
    ///   thread as part of the MapKit geocoding process and resumes on completion.
    /// - Note: The address is derived from `mapItem.address?.fullAddress`. If this field is
    ///   unavailable for the resolved map item, the method returns an empty string.
    /// - SeeAlso: `MKReverseGeocodingRequest`, `MKMapItem`, `CLGeocoder`
    func getFullAddress(_ location: CLLocation) async -> String {
        guard let request = MKReverseGeocodingRequest(location: location),
            let mapItem = try? await request.mapItems.first
        else {
            return ""
        }

        return mapItem.address?.fullAddress ?? ""
    }

    /// Finds the nearest saved place within 30 meters of a location.
    ///
    /// Fetches saved `Place` records from the model context, measures each place's distance
    /// from the supplied location, and returns the closest one within the search radius.
    /// If fetching fails or no place is close enough, this method returns `nil`.
    ///
    /// - Parameters:
    ///   - currentLocation: The location used as the origin for distance calculations.
    ///   - context: The SwiftData model context used to fetch saved places.
    /// - Returns: The nearest `Place` within 30 meters, or `nil` if none is found or fetching fails.
    func findClosestPlace(to currentLocation: CLLocation, context: ModelContext)
        -> Place?
    {
        if let places = try? context.fetch(FetchDescriptor<Place>()) {
            return
                places
                .map {
                    (
                        place: $0,
                        distance: $0.clLocation.distance(from: currentLocation)
                    )
                }
                .filter { $0.distance < 30.0 }
                .min(by: { $0.distance < $1.distance })?
                .place
        }

        return nil
    }
}
