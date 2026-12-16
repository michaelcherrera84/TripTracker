//
//  PreviewCompanies.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/9/26.
//

import Foundation

enum PreviewCompanies: CaseIterable {
    case DoorDash, GrubHub

    private static let doorDash = Company(name: "DoorDash", phone: "(855) 431-0459")
    private static let grubHub = Company(name: "GrubHub")

    var company: Company {
        switch self {
        case .DoorDash:
            Self.doorDash

        case .GrubHub:
            Self.grubHub
        }
    }

    static var companies: [Company] {
        allCases.map(\.company)
    }
}
