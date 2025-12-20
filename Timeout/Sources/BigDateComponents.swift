//
//  BigDateComponents.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/19.
//

import BigNum
import Foundation

struct BigDateComponents {
    var identifier: Any? = nil
    var timeZone: BigDuration? = nil
    var era: Int? = nil
    var year: BigInt? = nil
    var month: Int? = nil
    var day: BigInt? = nil
    var hour: Int? = nil
    var minute: Int? = nil
    var second: Int? = nil
    var fraction: BigRational? = nil
    var weekday: Int? = nil
    
    // None of the following are actually used yet
    var weekdayOrdinal: Int? = nil
    var quarter: Int? = nil
    var weekOfMonth: Int? = nil
    var weekOfYear: Int? = nil
    var yearForWeekOfYear: Int? = nil
    
    init(identifier: Any? = nil, timeZone: BigDuration? = nil, era: Int? = nil, year: BigInt? = nil, month: Int? = nil, day: BigInt? = nil, hour: Int? = nil, minute: Int? = nil, second: Int? = nil, fraction: BigRational? = nil, weekday: Int? = nil, weekdayOrdinal: Int? = nil, quarter: Int? = nil, weekOfMonth: Int? = nil, weekOfYear: Int? = nil, yearForWeekOfYear: Int? = nil) {
        self.identifier = identifier
        self.timeZone = timeZone
        self.era = era
        self.year = year
        self.month = month
        self.day = day
        self.hour = hour
        self.minute = minute
        self.second = second
        self.fraction = fraction
        self.weekday = weekday
        self.weekdayOrdinal = weekdayOrdinal
        self.quarter = quarter
        self.weekOfMonth = weekOfMonth
        self.weekOfYear = weekOfYear
        self.yearForWeekOfYear = yearForWeekOfYear
    }
    
    init(_ components: DateComponents) {
        self.identifier = components.calendar?.identifier
        self.timeZone = components.timeZone != nil ? .seconds(components.timeZone!.secondsFromGMT()) : nil
        self.era = components.era
        self.year = components.year != nil ? BigInt(components.year!) : nil
        self.month = components.month
        self.day = components.day != nil ? BigInt(components.day!) : nil
        self.hour = components.hour
        self.minute = components.minute
        self.second = components.second
        self.fraction = components.nanosecond != nil ? durationRational(components.nanosecond!, 1_000_000_000) : nil
        self.weekday = components.weekday
        self.weekdayOrdinal = components.weekdayOrdinal
        self.quarter = components.quarter
        self.weekOfMonth = components.weekOfMonth
        self.weekOfYear = components.weekOfYear
        self.yearForWeekOfYear = components.yearForWeekOfYear
    }
}
