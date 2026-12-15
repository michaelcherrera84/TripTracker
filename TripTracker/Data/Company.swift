//
//  Company.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/9/26.
//

import Foundation
import SwiftData

@Model
class Company {

    var name: String
    var address: String?
    var phone: String?
    var email: String?

    init(name: String, address: String? = nil, phone: String? = nil, email: String? = nil) {
        self.name = name
        self.address = address
        self.phone = phone
        self.email = email
    }
}
