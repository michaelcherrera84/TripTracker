//
//  LocationManager.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 7/27/26.
//

import CoreLocation
import Observation


/// A main-actor, observable wrapper around `CLLocationManager` that centralizes
/// location authorization and tracking for the app.
/// 
/// LocationManager exposes the current authorization status, most recent
/// location, and last error, and provides convenience methods to request
/// permissions, full-accuracy access, and to start/stop location updates.
///
/// - Important: This type is annotated with `@MainActor`, ensuring that all
///   state changes and delegate callbacks are delivered on the main thread,
///   which is appropriate for UI-bound state. It is also annotated with
///   `@Observable` so SwiftUI views can react to changes.
/// - Note: Remember to add the appropriate Info.plist keys for location usage
///   (e.g., `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription`,
///   and `NSLocationTemporaryUsageDescriptionDictionary`) and configure the
///   "TripTracking" purpose string used for temporary full-accuracy requests.
/// - SeeAlso: `CLLocationManager`, `CLAuthorizationStatus`
///
/// Properties:
/// - `authorizationStatus`: The current `CLAuthorizationStatus` as reported by
///   the underlying `CLLocationManager`. Updated whenever authorization changes.
/// - `currentLocation`: The most recently received `CLLocation`, or `nil` if no
///   location has been delivered yet.
/// - `lastError`: The most recent error encountered by the location manager,
///   useful for debugging or user messaging.
///
/// Initialization:
/// - Sets up the `CLLocationManager` delegate, desired accuracy, distance filter
///   (5 meters), and disables automatic pausing of updates for continuous tracking.
///
/// Authorization:
/// - `requestWhenInUse()`: Prompts the user for when-in-use location permission.
/// - `requestAlways()`: Prompts the user for always-on location permission. You
///   should typically call this after when-in-use permission has been granted,
///   and only when your feature requires background updates.
/// - `requestFullAccuracy()`: Requests temporary full-accuracy authorization using
///   the "TripTracking" purpose key. Ensure the corresponding purpose description
///   is present in Info.plist.
///
/// Tracking:
/// - `startTracking()`: Begins continuous location updates with the configured
///   accuracy and distance filter.
/// - `stopTracking()`: Stops continuous location updates. (Note: Ensure this
///   implementation calls `stopUpdatingLocation()` to actually stop updates.)
///
/// Delegate behavior:
/// - Updates `authorizationStatus` in `locationManagerDidChangeAuthorization`.
/// - Sets `currentLocation` to the last element in `didUpdateLocations`.
/// - Captures errors in `lastError` from `didFailWithError`.
@Observable
@MainActor
class LocationManager: NSObject {
    private let manager = CLLocationManager()

    var authorizationStatus: CLAuthorizationStatus
    var currentLocation: CLLocation?
    var lastError: Error?

    var hasLocationPermission: Bool {
        authorizationStatus == .authorizedWhenInUse ||
        authorizationStatus == .authorizedAlways
    }

    var hasAlwaysPermission: Bool {
        authorizationStatus == .authorizedAlways
    }

    var canTrackTripsInBackground: Bool {
        authorizationStatus == .authorizedAlways
    }

    override init() {
        authorizationStatus = manager.authorizationStatus

        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.allowsBackgroundLocationUpdates = true
        manager.pausesLocationUpdatesAutomatically = false
        manager.activityType = .automotiveNavigation
    }

    /// Requests "When In Use" location authorization from the user.
    ///
    /// Call this when your app needs access to the user's location only while the app
    /// is in the foreground. The system will present a permission prompt if the user
    /// has not already made a choice. The resulting authorization state is reflected
    /// in `authorizationStatus` via the `CLLocationManagerDelegate` callback
    /// `locationManagerDidChangeAuthorization(_:)`.
    ///
    /// Requirements:
    /// - Ensure `NSLocationWhenInUseUsageDescription` is present in your Info.plist
    ///   with a user-facing explanation of why location is needed.
    ///
    /// Notes:
    /// - If the user grants "When In Use" permission and your feature later requires
    ///   background access, follow up with `requestAlways()`.
    /// - This method must be called on the main actor (this type is `@MainActor`),
    ///   which is appropriate for presenting system UI.
    /// - No location updates will start automatically as a result of authorization;
    ///   call `startTracking()` to begin receiving locations after permission is granted.
    func requestWhenInUse() {
        manager.requestWhenInUseAuthorization()
    }

    /// Requests "Always" location authorization from the user.
    ///
    /// Call this after your app has already been granted "When In Use" authorization
    /// and your feature clearly requires background location access (e.g., turn-by-turn
    /// navigation, fitness tracking, or trip recording when the app is not in the
    /// foreground). The system may present one or more prompts depending on the user's
    /// prior decisions and platform policies.
    ///
    /// Behavior:
    /// - On success, the app can receive location updates while in the background,
    ///   subject to system power and privacy policies.
    /// - The resulting authorization state is reflected in `authorizationStatus` via
    ///   the delegate callback `locationManagerDidChangeAuthorization(_:)`.
    ///
    /// Requirements:
    /// - Include `NSLocationAlwaysAndWhenInUseUsageDescription` in Info.plist with a
    ///   clear, user-facing explanation of why background access is needed.
    /// - Also include `NSLocationWhenInUseUsageDescription`, as "Always" builds on
    ///   "When In Use" permission.
    /// - Enable the "Location updates" background mode in your target capabilities if
    ///   you intend to receive updates while the app is backgrounded.
    ///
    /// Notes:
    /// - Be judicious when requesting "Always" access; only request it when a core
    ///   feature requires background updates, and ideally after demonstrating value
    ///   with "When In Use" access.
    /// - Authorization prompts must be triggered from the foreground and on the main
    ///   thread. This type is `@MainActor`, so calls here are safe.
    /// - Even with "Always" authorization, the system may throttle or batch updates to
    ///   conserve power. Use appropriate accuracy and distance filters.
    /// - For temporary precision needs, consider `requestFullAccuracy()` alongside
    ///   "Reduced Accuracy" user settings.
    func requestAlways() {
        manager.requestAlwaysAuthorization()
    }

    /// Requests temporary full-accuracy location access using the "TripTracking" purpose key.
    ///
    /// Call this when your feature needs the most precise location data for a short period,
    /// especially if the user has selected Reduced Accuracy in system settings. The system
    /// may present a prompt explaining why precise location is needed, using the purpose
    /// string you provide in Info.plist.
    ///
    /// Behavior:
    /// - If the app currently has Reduced Accuracy, the system may elevate accuracy
    ///   temporarily upon user approval.
    /// - If already at Full Accuracy, the request is effectively a no-op.
    /// - The result is delivered asynchronously via the standard location callbacks,
    ///   not through a completion handler on this method.
    ///
    /// Requirements:
    /// - Add NSLocationTemporaryUsageDescriptionDictionary to your Info.plist with an entry
    ///   for the "TripTracking" key that contains a user-facing explanation of why precise
    ///   location is needed temporarily.
    /// - Ensure you already have When In Use (or Always) authorization; this call does not
    ///   request base authorization.
    ///
    /// Notes:
    /// - Use sparingly and only while the precise data is essential (e.g., starting or
    ///   ending a trip, calibrating a route). Consider reverting your accuracy settings
    ///   after the high-precision need has passed.
    /// - This method must be called on the main actor; `LocationManager` is annotated with
    ///   @MainActor, so calls from UI code are safe.
    /// - To begin receiving updated locations, ensure you have started updates via
    ///   startTracking().
    ///
    /// SeeAlso:
    /// - CLLocationManager.requestTemporaryFullAccuracyAuthorization(withPurposeKey:)
    /// - CLLocationManager.accuracyAuthorization
    func requestFullAccuracy() {
        manager.requestTemporaryFullAccuracyAuthorization(
            withPurposeKey: "TripTracking"
        )
    }

    /// Begins continuous location updates using the configured accuracy and distance filter.
    ///
    /// Call this after obtaining appropriate authorization (e.g., When In Use or Always).
    /// The underlying `CLLocationManager` will start delivering location updates to
    /// `locationManager(_:didUpdateLocations:)`, which updates `currentLocation`.
    ///
    /// Behavior:
    /// - Respects `desiredAccuracy` (default: `kCLLocationAccuracyBest`) and `distanceFilter` (default: 5 meters).
    /// - Because `pausesLocationUpdatesAutomatically` is set to `false`, updates are not automatically paused.
    /// - Delivery occurs on the main actor (this type is `@MainActor`), making it safe for UI-bound state.
    ///
    /// Requirements:
    /// - Ensure the appropriate Info.plist keys are present (e.g., `NSLocationWhenInUseUsageDescription`,
    ///   and if needed, `NSLocationAlwaysAndWhenInUseUsageDescription`).
    /// - For background updates, also enable the "Location updates" background mode and request "Always" authorization.
    ///
    /// Notes:
    /// - If authorization has not been granted, no locations will be delivered and the system may prompt depending on state.
    /// - Consider calling `requestFullAccuracy()` if you need temporary precise location when the user has Reduced Accuracy enabled.
    /// - Stop updates by calling `stopTracking()` when they are no longer needed to conserve power.
    ///
    /// SeeAlso:
    /// - `CLLocationManager.startUpdatingLocation()`
    /// - `stopTracking()`
    /// - `requestWhenInUse()`, `requestAlways()`, `requestFullAccuracy()`
    func startTracking() {
        manager.startUpdatingLocation()
    }

    /// Stops continuous location updates initiated by `startTracking()`.
    ///
    /// Call this method when you no longer need location updates to conserve battery
    /// and system resources. It instructs the underlying `CLLocationManager` to cease
    /// delivering location updates to `locationManager(_:didUpdateLocations:)`.
    ///
    /// Behavior:
    /// - Halts delivery of new `CLLocation` updates until `startTracking()` is called again.
    /// - Does not clear `currentLocation` or `lastError`; they remain available for reference.
    /// - Safe to call multiple times; subsequent calls have no additional effect.
    ///
    /// Requirements:
    /// - Ensure your app logic accounts for paused updates, especially if UI depends on
    ///   live location data (e.g., disable UI elements or show a "tracking paused" state).
    ///
    /// SeeAlso:
    /// - `startTracking()`
    /// - `CLLocationManager.stopUpdatingLocation()`
    func stopTracking() {
        manager.stopUpdatingLocation()
    }
}

extension LocationManager: CLLocationManagerDelegate {
    /// Tells the delegate that the app’s authorization to use location services has changed.
    ///
    /// The system calls this method whenever the authorization status or accuracy authorization
    /// for the provided `CLLocationManager` instance changes. Use this callback to update UI,
    /// enable/disable features, or start/stop location updates in response to the user’s choice
    /// or system policy changes.
    ///
    /// In this implementation, the method synchronizes `authorizationStatus` with the manager’s
    /// current `authorizationStatus` so observers (e.g., SwiftUI views) can react to changes.
    ///
    /// - Parameter manager: The `CLLocationManager` instance reporting the change.
    ///
    /// Discussion:
    /// - This delegate method is preferred over the deprecated `locationManager(_:didChangeAuthorization:)`.
    /// - It may be called on app launch, after calling `requestWhenInUseAuthorization()` or
    ///   `requestAlwaysAuthorization()`, when the user changes permissions in Settings, or when
    ///   accuracy authorization changes (e.g., Reduced vs. Full Accuracy).
    /// - Consider also checking `manager.accuracyAuthorization` if your feature depends on
    ///   precise location, and requesting temporary full accuracy when appropriate.
    /// - Because `LocationManager` is annotated with `@MainActor`, updates here are delivered
    ///   on the main thread, which is appropriate for updating observable state and UI.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    /// Tells the delegate that new location data is available.
    ///
    /// The system calls this method with an array of `CLLocation` objects that
    /// represent the most recent location updates. The array is ordered from
    /// oldest to newest, so `locations.last` typically contains the most recent
    /// reading. Use this callback to consume location updates, update UI, record
    /// trips, or trigger domain-specific logic.
    ///
    /// In this implementation, the most recent location is assigned to
    /// `currentLocation` so observers can react to changes.
    ///
    /// Parameters:
    /// - manager: The `CLLocationManager` instance delivering the updates.
    /// - locations: An array of new `CLLocation` objects. The array may contain
    ///   multiple entries if the system batched updates for power efficiency.
    ///
    /// Discussion:
    /// - This method can be called frequently; avoid heavy work on the main thread.
    ///   If you need to perform expensive processing or persistence, hand off to a
    ///   background task or actor.
    /// - Readings may be stale or less accurate when the device has poor GPS or
    ///   network conditions. Inspect properties like `horizontalAccuracy`,
    ///   `verticalAccuracy`, and `timestamp` on each `CLLocation` to validate
    ///   suitability for your use case.
    /// - If your feature depends on precise location, consider checking
    ///   `manager.accuracyAuthorization` and requesting temporary full accuracy
    ///   with `requestFullAccuracy()` when appropriate.
    /// - Delivery of updates depends on the configured `desiredAccuracy`,
    ///   `distanceFilter`, and system policies (e.g., power, background mode,
    ///   and authorization state).
    /// - When tracking is no longer needed, call `stopTracking()` to conserve power.
    ///
    /// SeeAlso:
    /// - `CLLocationManager.startUpdatingLocation()`
    /// - `CLLocationManager.stopUpdatingLocation()`
    /// - `CLLocation`
    /// - `CLLocationManager.accuracyAuthorization`
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        currentLocation = locations.last
    }

    /// Tells the delegate that the location manager was unable to retrieve a location or encountered an error.
    ///
    /// The system calls this method when `CLLocationManager` experiences a failure while
    /// attempting to determine the device’s location or when an error occurs during
    /// location updates. Use this callback to inspect the error, update UI, and decide
    /// whether to retry, degrade functionality, or inform the user.
    ///
    /// In this implementation, the most recent error is stored in `lastError` so observers
    /// can react (e.g., show an alert or diagnostic message).
    ///
    /// Parameters:
    /// - manager: The `CLLocationManager` instance reporting the failure.
    /// - error: An error describing what went wrong. Common values include:
    ///   - `CLError.locationUnknown`: The location manager was unable to obtain a location right now.
    ///     This condition is often temporary; you can continue waiting for updates.
    ///   - `CLError.denied`: The user denied location services for the app. You should stop
    ///     further location requests and guide the user to Settings if appropriate.
    ///   - `CLError.network`: The network was unavailable or a network error occurred.
    ///   - `CLError.headingFailure`: The heading could not be determined.
    ///   Inspect `CLError.Code` for a comprehensive list.
    ///
    /// Discussion:
    /// - Not all errors are fatal. For example, `locationUnknown` typically indicates a transient
    ///   condition; keep listening for updates rather than stopping.
    /// - If the error indicates permission denial (`denied`) or restrictions, consider stopping
    ///   updates and prompting the user with guidance.
    /// - Because `LocationManager` is annotated with `@MainActor`, this callback is handled on the
    ///   main thread, which is safe for updating observable state and UI.
    /// - Avoid repeatedly prompting the user for permissions; instead, provide a clear path to
    ///   Settings when appropriate.
    ///
    /// SeeAlso:
    /// - `CLError`
    /// - `CLLocationManagerDelegate`
    /// - `locationManager(_:didUpdateLocations:)`
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: any Error
    ) {
        lastError = error
    }
}
