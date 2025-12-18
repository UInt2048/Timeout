//
//  DateJulian.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation
import BigNum

// Seconds since March 1, 0, 00:00:00 UTC in Julian calendar
let julianCFStart = CFAbsoluteDate(absoluteCF: .seconds(-63140515200), isPositiveLeapSecond: .zero)

// Seconds since March 1, 0, 00:00:00 TAI in Julian calendar
let julianTAIStart = TAIAbsoluteDate(absoluteTAI: .seconds(-63140515200))

public func julianCF(_ year: Int64, _ month: Int64, _ day: Int64,
                        hour: Int64, minute: Int64, second: Int64, nanosecond: Int64 = 0) -> CFAbsoluteDate {
    julianCF(year, month, day, .zero, hour: hour, minute: minute, second: second, nanosecond: nanosecond)
}

func julianCF(_ year: Int64, _ month: Int64, _ day: Int64,
              _ isPositiveLeapSecond: BigDuration,
              hour: Int64 = 0, minute: Int64 = 0, second: Int64 = 0, nanosecond: Int64 = 0) -> CFAbsoluteDate {
    let (group, groupRemainder) = floatdiv(year, 4)
    
    precondition(month <= 12)
    let months: [Int64] = [0, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31]
    let monthDays: Int64 = months[0 ..< Int(month)].reduce(0, +)
    
    let days: Int64 = 86400 * (group * 1461 + groupRemainder * 365 + monthDays + (day - 1))
    let time: Int64 = 3600 * hour + 60 * minute + second
    
    return julianCFStart +! .seconds(days) +! .seconds(time) +! .nanoseconds(nanosecond) ?! isPositiveLeapSecond
}

func getJulianDateComponents(_ date: any AbsoluteDateProtocol) -> DateComponents {
    if let absoluteCF = date as? (any CFDateProtocol) {
        guard absoluteCF.isPositiveLeapSecond == .zero else {
            let newDate = absoluteCF - .seconds(1)
            var components = getGregorianDateComponents(newDate)
            components.second! += 1
            return components
        }
    }
    
    var days: DurationInteger, time: BigDuration
    
    switch date {
    case let absoluteCF as any CFDateProtocol:
        let epoch: CFAbsoluteDuration = julianCFStart +!? .seconds(365 * 86400)
        (days, time) = (absoluteCF -! epoch as (any AbsoluteDateProtocol)) /!? .seconds(86400)
    case let absoluteTAI as TAIAbsoluteDate:
        let epoch: TAIAbsoluteDuration = julianTAIStart +? .seconds(365 * 86400)
        (days, time) = (absoluteTAI - epoch) /? .seconds(86400)
    default:
        preconditionFailure()
    }
    
    return getJulianDateComponents(days: days, time: time)
}

private func getJulianDateComponents(days: DurationInteger, time: CFAbsoluteDuration) -> DateComponents {
    var (group, day) = floatdiv(days, 1461)

    let (seconds, _) = time.timeComponents
    let (nanoseconds, _) = time.timeNanoseconds
    
    let result = multiplediv(seconds, [3600, 60, 1])
    let (hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]))
    
    let years: [DurationInteger] = [365, 365, 366, 365]
    var year: DurationInteger = group * 4
    
    for numDays in years {
        if day - numDays >= 0 {
            day -= numDays
            year += 1
        } else {
            break
        }
    }
    
    let isLeapYear: DurationInteger = mod(year, 4) == 2 ? 1 : 0
    let daysSinceYearStart = day
    
    let months: [DurationInteger] = [31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31, 28 + isLeapYear]
    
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
    
    let y1 = 5 * mod(year - 1, 4)
    let y2 = 3 * (year - 1)
    let yearDayOfWeek = mod(2 + y1 + y2, 7)
    let weekday = mod(yearDayOfWeek + daysSinceYearStart, 7) + 1
    
    let era = year >= 1 ? 1 : 0
    year = year >= 1 ? year : -year + 1
    
    return DateComponents(era: era, year: Int(year), month: month, day: Int(day),
                          hour: hour, minute: minute, second: second,
                          nanosecond: Int(nanoseconds),
                          weekday: Int(weekday))
}
