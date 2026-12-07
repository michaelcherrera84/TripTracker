//
//  TripManager.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import CoreLocation
import MapKit
import Foundation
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
    func startTrip(using context: ModelContext, deliveryMode: Bool) throws {
        let trip = Trip()

        if deliveryMode {
            trip.deliveryMode = true;
        }

        context.insert(trip)
        try context.save()

        currentTrip = trip
    }

    /// Ends the current trip, updates summary metrics, and persists the changes.
    ///
    /// This method:
    /// - Sets `endedAt` on the active `Trip` to the current date/time.
    /// - Computes the trip duration and, if positive, updates `averageSpeed` as `totalDistance / duration`.
    /// - Saves the provided `ModelContext` to persist the updated trip data.
    ///
    /// - Parameter context: The `ModelContext` used to save changes to the current trip.
    /// - Throws: Rethrows any error encountered while saving the context.
    /// - Important: If no trip is active (`currentTrip` is `nil`), the method returns without doing anything.
    /// - Note: Average speed is only computed when the duration is greater than zero.
    /// - SeeAlso: `startTrip(using:)`, `recordLocation(_:context:)`
    func endTrip(using context: ModelContext) async throws {
        guard let trip = currentTrip, let location = lastLocation else { return }

        trip.endedAt = .now

        let duration = trip.endedAt!.timeIntervalSince(trip.startedAt)

        if duration > 0 {
            trip.averageSpeed = trip.totalDistance / duration
        }

        trip.endAddress = await getFullAddress(location)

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


    /// Records a new location update for the current trip and persists it to the provided model context.
    ///
    /// This method:
    /// - Returns immediately if no trip is active (`currentTrip` is `nil`) or if the trip is currently marked as stopped.
    /// - Calculates the distance from the previous location and updates the trip's `totalDistance` and the current leg's distance.
    /// - Updates the trip's `maxSpeed` if the new location's speed exceeds the previous maximum.
    /// - Creates a new `LocationPoint` from the provided `CLLocation`, appends it to the trip, and saves the context.
    ///
    /// - Parameters:
    ///   - location: The new `CLLocation` to record.
    ///   - context: The `ModelContext` used to persist changes.
    /// - Throws: Rethrows any error encountered while saving the context.
    /// - Important: Call this method only while a trip is in progress.
    /// - SeeAlso: `startTrip(using:)`, `endTrip(using:)`, `addStop(_:context:)`
    func recordLocation(_ location: CLLocation, context: ModelContext) async throws {
        if isStopped { return }
        guard let trip = currentTrip else { return }

        if trip.locationPoints.isEmpty {
            trip.startAddress = await getFullAddress(location)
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
    func addStop(_ stop: Stop, context: ModelContext) throws {
        guard let trip = currentTrip else { return }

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
}
