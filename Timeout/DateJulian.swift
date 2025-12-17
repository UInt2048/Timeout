//
//  DateJulian.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation

// Seconds since March 1, 0 in Julian calendar
let julianEraStart: AbsoluteTime = .seconds(-63140515200)

func setJulianDate(_ year: Int64, _ month: Int64, _ day: Int64, hour: Int64, minute: Int64 = 0, second: Int64 = 0, nanosecond: Int64 = 0) -> AbsoluteDate {
    let (group, groupRemainder) = floatdiv(year, 4)
    
    precondition(month <= 12)
    let months: [Int64] = [0, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31]
    let monthDays: Int64 = months[0 ..< Int(month)].reduce(0, +)
    
    let date: Int64 = (group * 1461 + groupRemainder * 365 + monthDays + (day - 1))
    let time: Int64 = 3600 * hour + 60 * minute + second
    
    return AbsoluteDate(secondsSinceReferenceDate: Int64(one_day) * date + time, nanoseconds: nanosecond) + julianEraStart
}

func getJulianDateComponents(date: AbsoluteDate) -> DateComponents {
    if date.isCurrentlyPositiveLeapSecond() {
        var result = getGregorianDateComponents(date: date - .seconds(1))
        result.second! += 1
        return result
    }
    
    // Seconds since March 1, 1 in Julian calendar
    let (_day, julian) = getIntervalRemainder(interval: interval(date: date, absoluteTime: julianEraStart + .seconds(365 * 86400)))
    var (group, day) = floatdiv(_day, 1461)

    let (seconds, attoseconds) = julian.timeComponents
    let result = multiplediv(seconds, [3600, 60, 1])
    let (hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]))
    
    let years: [Int64] = [365, 365, 366, 365]
    var year: Int64 = group * 4
    
    for numDays in years {
        if day - numDays >= 0 {
            day -= numDays
            year += 1
        } else {
            break
        }
    }
    
    let isLeapYear: Int64 = mod(year, 4) == 2 ? 1 : 0
    let daysSinceYearStart = day
    
    let months: [Int64] = [31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31, 28 + isLeapYear]
    
    var month = 1
    year += 1
    day += 1
    
    for numDays in months {
        if day - numDays >= 1 {
            day -= numDays
            month += 1
        } else {
            break
        }
    }
    
    let yearDayOfWeek = mod(2 + 5 * mod(year - 1, 4) + 3 * (year - 1), 7)
    let weekday = mod(yearDayOfWeek + daysSinceYearStart, 7) + 1
    
    let era = year >= 1 ? 1 : 0
    year = year >= 1 ? year : -year + 1
    
    return DateComponents(era: era, year: Int(year), month: month, day: Int(day),
                          hour: hour, minute: minute, second: second,
                          nanosecond: Int(attoseconds / 1_000_000_000),
                          weekday: Int(weekday))
}
