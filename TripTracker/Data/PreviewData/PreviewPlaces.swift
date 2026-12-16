//
//  PreviewPlaces.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/8/26.
//

import Foundation

enum PreviewPlaces: CaseIterable {
    case StagingArea, ChickFilA, McDonalds, Hospital, Bank, Apple

    private static let stagingArea = Place(
        name: "Staging Area",
        address: "4313 Ambassador Caffery Pkwy, Lafayette, LA 70508",
        latitude: 30.159750,
        longitude: -92.050192
    )

    private static let chickFilA = Place(
        name: "Chick-fil-A",
        address: "101 Meadow Farm Dr, Lafayette, LA 70508",
        latitude: 30.158257433251148,
        longitude: -92.04607926471012
    )

    private static let mcDonalds = Place(
        name: "McDonalds",
        address: "2515 Kaliste Saloom Rd, Lafayette, LA 70508",
        latitude: 30.157068799738123,
        longitude: -92.04725758327767
    )

    private static let hospital = Place(
        name: "Our Lady of Lourdes Regional Medical Center",
        address: "4801 Ambassador Caffery Pkwy, Lafayette, LA 70508",
        latitude: 30.15055103785244,
        longitude: -92.03588449865777
    )

    private static let bank = Place(
        name: "Chase Bank",
        address: "600 Jefferson St, Lafayette, LA 70501",
        latitude: 30.223550214589043,
        longitude: -92.01909505024707
    )

    private static let apple = Place(
        name: "Apple",
        address: "1 Infinite Loop, Cupertino, CA",
        latitude: 37.33246641,
        longitude: -122.0312186
    )

    var place: Place {
        switch self {
        case .StagingArea:
            Self.stagingArea

        case .ChickFilA:
            Self.chickFilA

        case .McDonalds:
            Self.mcDonalds

        case .Hospital:
            Self.hospital

        case .Bank:
            Self.bank

        case .Apple:
            Self.apple
        }
    }

    static var places: [Place] {
        allCases.map(\.place)
    }
}
