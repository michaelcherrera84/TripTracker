//
//  Previews.swift
//  TripTracker
//
//  Created by Michael C. Herrera on 12/15/26.
//

import Foundation

extension Date {
    static func make(
        month: Int,
        day: Int,
        year: Int,
        hour: Int,
        minute: Int = 0
    ) -> Date {
        DateComponents(
            calendar: .current,
            timeZone: .current,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        ).date ?? .now
    }
}
