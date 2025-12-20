//
//  DateGregorian.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation
import BigNum

// Seconds since March 1, 0, 00:00:00 UTC in Gregorian calendar
let gregorianCFStart = CFAbsoluteDate(absoluteCF: .seconds(-63140342400), isPositiveLeapSecond: .zero)

// Seconds since March 1, 0, 00:00:00 TAI in Gregorian calendar
let gregorianTAIStart = TAIAbsoluteDate(absoluteTAI: .seconds(-63140342400))

public func gregorianCF<T: BinaryInteger>(_ year: T, _ month: T, _ day: T,
                                          hour: T, minute: T, second: T, fraction: BigDuration = .zero) -> CFAbsoluteDate {
    gregorianCF(year, month, day, .zero, hour: hour, minute: minute, second: second, fraction: fraction)
}

public func gregorianCF<T: BinaryInteger>(_ year: T, _ month: T, _ day: T,
                                          _ isPositiveLeapSecond: BigDuration,
                                          hour: T = 0, minute: T = 0, second: T = 0, fraction: BigDuration = .zero) -> CFAbsoluteDate {
    var y = year, m = month - 2
    if m < 1 {
        y -= 1
        m += 12
    }
    precondition(m <= 12)
    
    let result: [T] = multiplediv(y, [400, 100, 4, 1])
    let (group400, group100, group4, group1) = (result[0], result[1], result[2], result[3])
    
    let months: [T] = [0, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31]
    let monthDays: T = months[0 ..< Int(m)].reduce(0, +)
    
    let year: T = group400 * 146097 + group100 * 36524 + group4 * 1461 + group1 * 365
    let date: T = monthDays + (day - 1)
    let days: T = 86400 * (year + date)
    let time: T = 3600 * hour + 60 * minute + second
    
    return gregorianCFStart +! .seconds(days) +! .seconds(time) +! fraction ?! isPositiveLeapSecond
}

public func gregorianTAI<T: BinaryInteger>(_ year: T, _ month: T, _ day: T,
                                           hour: T = 0, minute: T = 0, second: T = 0, fraction: BigDuration = .zero) -> TAIAbsoluteDate {
    var y = year, m = month - 2
    if m < 1 {
        y -= 1
        m += 12
    }
    precondition(m <= 12)
    
    let result: [T] = multiplediv(y, [400, 100, 4, 1])
    let (group400, group100, group4, group1) = (result[0], result[1], result[2], result[3])
    
    let months: [T] = [0, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31]
    let monthDays: T = months[0 ..< Int(m)].reduce(0, +)
    
    let year: T = group400 * 146097 + group100 * 36524 + group4 * 1461 + group1 * 365
    let date: T = monthDays + (day - 1)
    let days: T = 86400 * (year + date)
    let time: T = 3600 * hour + 60 * minute + second
    
    return gregorianTAIStart + .seconds(days + time) + fraction
}

// Note this varies from stock behavior which uses the Julian before October 15, 1582:
// https://github.com/swiftlang/swift-foundation/blob/19e39796863c1176f6c809b50c0abe05e82cb0cf/Sources/FoundationEssentials/Calendar/Calendar_Gregorian.swift#L225
// Function taken from https://github.com/sbooth/JulianDayNumber/blob/7e963305ab2100c474cb5f2fe08b8e4a540bfe93/Sources/JulianDayNumber/GregorianCalendar.swift
func getGregorianDateComponents(_ date: any AbsoluteDateProtocol) -> BigDateComponents {
    if let absoluteCF = date as? (any CFDateProtocol) {
        guard absoluteCF.isPositiveLeapSecond == .zero else {
            let newDate = absoluteCF - .seconds(1)
            var components = getGregorianDateComponents(newDate)
            components.second! += 1
            return components
        }
    }
    
    let (day, time) = getModifiedJulianDayNumber(date)
    return getGregorianDateComponents(JD: day + 2400001, time: time)
}

private func getGregorianDateComponents<T: BinaryInteger & SignedInteger>(JD: T, time: BigDuration) -> BigDateComponents {
    let recurrenceCycle = (years: T(400), days: T(146097))
    
    // JDN values greater than maxJD cause arithmetic overflow
    // when computing L
    let maxJD = .max - 68569
    var cycles: T = 0

    // Translate out-of-range JDNs into the valid range using
    // multiples of the Gregorian calendar's 146097 day recurrence cycle
    var inRangeJD = JD
    
    if JD > maxJD || JD < 0 {
        let qr = JD.quotientAndRemainder(dividingBy: -recurrenceCycle.days)
        cycles = qr.quotient + 1
        inRangeJD = recurrenceCycle.days + qr.remainder
    }

    var L = inRangeJD + 68569
    let N = (4 * L) / 146097
    L = L - (146097 * N + 3) / 4
    let I = (4000 * (L + 1)) / 1461001
    L = L - (1461 * I) / 4 + 31
    let J = (80 * L) / 2447
    let D = L - (2447 * J) / 80
    L = J / 11
    let M = J + 2 - 12 * L
    var Y = 100 * (N - 49) + I + L

    if cycles != 0 {
        Y -= cycles * recurrenceCycle.years
    }
    
    let (seconds, remainder) = time.timeComponents
    
    let result = multiplediv(seconds, [3600, 60, 1])
    let (hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]))
    
    let era = Y >= 1 ? 1 : 0
    let year = Y >= 1 ? Y : -Y + 1
    
    let weekday = Int(mod(JD + 1, 7) + 1)

    return BigDateComponents(era: era, year: BigInt(year), month: Int(M), day: BigInt(D),
                             hour: hour, minute: minute, second: second, fraction: remainder, weekday: weekday)
}
