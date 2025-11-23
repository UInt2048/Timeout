//
//  DateAlgorithms.swift
//  AnalogClock
//
//  Created by Matthew Benedict on 2025/11/23.
//

import Foundation

func getUTCCalendar(identifier: Calendar.Identifier? = nil) -> Calendar {
    var calendar = Calendar.current
    if let identifier = identifier {
        calendar = Calendar(identifier: identifier)
    }
    let utc = TimeZone(secondsFromGMT: 0)!
    calendar.timeZone = utc
    return calendar
}

func bootTimeDelta(reference: Date) -> TimeInterval {
    var boottime = timeval()
    var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
    var size = MemoryLayout<timeval>.stride

    if (sysctl(&mib, 2, &boottime, &size, nil, 0) != -1 && boottime.tv_sec != 0) {
        let bootTime: TimeInterval = Double(boottime.tv_sec) + Double(boottime.tv_usec) / 1e6
        let now = reference.timeIntervalSince1970
        return bootTime - now
    }
    return 0
}

func getContinuousTimeInterval(ticks: UInt64) -> TimeInterval {
    var s_timebase_info = mach_timebase_info_data_t()
    mach_timebase_info(&s_timebase_info)
    let corrected : UInt64 = ticks * UInt64(s_timebase_info.numer) / UInt64(s_timebase_info.denom)
    return TimeInterval(corrected) / 1e9
}

func getIntervalRemainder(interval: TimeInterval) -> (Int, Double) {
    var days = Int(interval) / 86400
    var time = interval.truncatingRemainder(dividingBy: 86400)
    if time < 0 {
        time += 86400
        days -= 1
    }
    return (days, time)
}

func absoluteDelta(_ interval: TimeInterval) -> TimeInterval {
    var i = interval.truncatingRemainder(dividingBy: 86400)
    if i < 0 {
        i += 86400
    }
    return i
}

func getCalendarTuple(time: Date, calendar: Calendar) -> (String, String, String, String) {
    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    
    let formatted: [String] = formatDate(formatter: formatter, time: time,
                                         args: ["EEEE", "dd", "MMMM [M], y G", "HH:mm:ss.SSS"])
    return (formatted[0], formatted[1], formatted[2], formatted[3])
}

func getJulianTuple(time: Date) -> (String, String, String, String) {
    let calendar = Calendar(identifier: .ethiopicAmeteMihret)
    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    let formatted: [String] = formatDate(formatter: formatter, time: time,
                                         args: ["EEEE", "HH:mm:ss.SSS"])
    
    
    // Seconds since March 1, 1 in Julian calendar
    let julian: TimeInterval = time.timeIntervalSinceReferenceDate + 63108979200
    
    let groupConst = 126230400 // 365.25 * 4 * 86400
    var group = Int(julian) / groupConst
    var groupRemainder = julian.truncatingRemainder(dividingBy: Double(groupConst))
    
    if groupRemainder < 0 {
        group -= 1
        groupRemainder += Double(groupConst)
    }
    
    let years: [Int] = [365, 365, 366, 365]
    let monthNames: [String] = ["Martius", "Aprilis", "Maius", "Iunius", "Quintilis", "Sextilis", "September", "October", "November", "December", "Ianuarius", "Februarius"]
        
    var day: Int = Int(groupRemainder) / 86400
    var year: Int = group * 4
    
    for numDays in years {
        if day - numDays >= 0 {
            day -= numDays
            year += 1
        } else {
            break
        }
    }
    
    let isLeapYear: Int = (year % 4 == 2 ? 1 : 0)
    let months = [31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 31, 28 + isLeapYear]
    year += 1
    
    var month = 0
    for numDays in months {
        if day - numDays >= 0 {
            day -= numDays
            month += 1
        } else {
            break
        }
    }
    
    let yearStr = year >= 1 ? "\(year) AD" : "\(-year + 1) BC"
    
    return (formatted[0], String(format: "%02d", day + 1),
            "\(monthNames[month]) [\(month + 1)], \(yearStr)", formatted[1])
}

func getMayanTuple(time: Date) -> (String, String, String, String) {
    let calendar = Calendar(identifier: .ethiopicAmeteMihret)
    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    let formatted: [String] = formatDate(formatter: formatter, time: time,
                                         args: ["EEEE", "HH:mm:ss.SSS"])
    
    // Seconds since August 11, -3113 in Gregorian calendar
    let mayan: TimeInterval = time.timeIntervalSinceReferenceDate - 377740800 + (13 * 144000 * 86400)
    let piktun = Int(mayan) / (2880000 * 86400)
    var remainder = mayan.truncatingRemainder(dividingBy: 2880000 * 86400)
    let baktun = Int(remainder) / (144000 * 86400)
    remainder = remainder.truncatingRemainder(dividingBy: 144000 * 86400)
    let katun = Int(remainder) / (7200 * 86400)
    remainder = remainder.truncatingRemainder(dividingBy: 7200 * 86400)
    let tun = Int(remainder) / (360 * 86400)
    remainder = remainder.truncatingRemainder(dividingBy: 360 * 86400)
    let winal = Int(remainder) / (20 * 86400)
    remainder = remainder.truncatingRemainder(dividingBy: 20 * 86400)
    let days = Int(remainder) / 86400
    
    return (formatted[0], String(format: "%02d", days),
        String(format: "%02d.%02d.%02d.%02d.%02d", piktun, baktun, katun, tun, winal),
        formatted[1])
}

func getBabylonTuple(time: Date) -> (String, String, String, String) {
    let calendar = Calendar(identifier: .ethiopicAmeteMihret)
    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    let formatted: [String] = formatDate(formatter: formatter, time: time,
                                         args: ["EEEE", "HH:mm:ss.SSS"])
    
    let convDate = calcDateEAS(time)
    return (formatted[0], String(format: "%02d", convDate.0),
            "\(convDate.2) [\(convDate.1)], \(convDate.5) SE", formatted[1])
}

func getSumerianTuple(time: Date) -> (String, String, String, String) {
    let calendar = Calendar(identifier: .ethiopicAmeteMihret)
    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    let formatted: [String] = formatDate(formatter: formatter, time: time,
                                         args: ["EEEE", "HH:mm:ss.SSS"])
    
    let convDate = calcDateEAS(time)
    return (formatted[0], String(format: "%02d", convDate.0),
            "\(convDate.3) [\(convDate.1)], \(convDate.4) AN", formatted[1])
}

// For debugging purposes
func getEpoch(_ identifier: Calendar.Identifier, _ era: Int, _ year: Int, _ month: Int, _ day: Int, _ hr: Int, _ min: Int, _ sec: Int) {
    var calendar = Calendar(identifier: identifier)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    let components = DateComponents(era: era, year: year, month: month, day: day, hour: hr, minute: min, second: sec)
    let date = calendar.date(from: components)!

    print(date.timeIntervalSinceReferenceDate)
    print(getCalendarTuple(time: date, calendar: Calendar(identifier: .gregorian)))
    print(getCalendarTuple(time: date, calendar: calendar))
    print(getJulianTuple(time: date))
}

func getFormatter(digits: Int) -> NumberFormatter {
    let ffloat = NumberFormatter()
    ffloat.numberStyle = .decimal
    ffloat.locale = .current
    ffloat.minimumFractionDigits = digits
    ffloat.maximumFractionDigits = digits
    return ffloat
}

func format(value: Any, digits: Int = 0) -> String {
    getFormatter(digits: digits).string(for: value)!
}

func formatDate(formatter: DateFormatter, time: Date, args: [String]) -> [String] {
    args.map {
        formatter.dateFormat = $0
        return formatter.string(from: time)
    }
}
