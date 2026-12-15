//
//  PreviewCompany.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/9/26.
//

import Foundation

enum PreviewCompany {
    static func make() -> Company {
        return Company(
            name: "DoorDash",
            address: "123 Main St, Los Angelas, CA",
            phone: "555-555-5555",
            email: "door@dash.com"
        )
    }
}
