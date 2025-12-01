//
//  CalendarTuple.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation
typealias CalendarTuple = (weekday: String, day: String, month: String, time: String)

func getCalendarTuple(date: AbsoluteDate, identifier: Calendar.Identifier) -> CalendarTuple {
    let components = getComponents(time: date, componentsSource: .earth, identifier: identifier)
    let mandatory = tupleMandatoryFormat(components: components)
    
    let calendar = getUTCCalendar(identifier: identifier)
    
    let months = calendar.monthSymbols
    let monthNumber = components.month ?? 1
    let month = months[safe: monthNumber - 1] ?? String(format: "%02d", monthNumber)
    
    let eras = calendar.eraSymbols
    let eraNumber = components.era ?? 0
    var era = eras[safe: eraNumber] ?? String(format: "%02d", eraNumber)

    if calendar.identifier == .ethiopicAmeteMihret {
        if era == "ERA0" {
            era = "AA"
        } else if era == "ERA1" {
            era = "AM"
        }
    }
    
    return (mandatory.weekday,
            String(format: "%02d", components.day ?? 0),
            "\(month) [\(monthNumber)], \(components.year ?? 0) \(era)",
            mandatory.time)
}

func getJulianTuple(date: AbsoluteDate) -> CalendarTuple {
    let monthNames: [String] = ["Martius", "Aprilis", "Maius",
                                "Iunius", "Quintilis", "Sextilis",
                                "September", "October", "November",
                                "December", "Ianuarius", "Februarius"]
    
    let components = getJulianDateComponents(date: date)
    let mandatory = tupleMandatoryFormat(components: components, identifier: "julian", componentsSource: .earth)
    
    enum MonthType: Int {
        case commonFeb = 28
        case leapFeb = 29
        case thirty = 30
        case formerShort31 = 31
        case formerLong31 = 32
    }
    
    let monthTypes: [MonthType] = [.formerLong31, .thirty, .formerLong31,
                                   .thirty, .formerLong31, .formerShort31,
                                   .thirty, .formerLong31, .thirty,
                                   .formerShort31, .formerShort31,
                                   (components.year! % 4 == 3) ? .leapFeb : .commonFeb
    ]
    
    func romanDiff(_ val: Int, _ less: Int, string: String) -> String {
        let num = val - less + 1 // Romans count inclusively
        if num == 1 {
            return string
        }
        if num == 2 {
            return "Prid. \(string)"
        }
        return "a.d. \(num.romanNumeral) \(string)"
    }
    
    let day = components.day!
    let monthType = monthTypes[components.month! - 1]
    var dayString: String
    
    if (monthType == .formerLong31) {
        if day == 1 {
            dayString = "Kal."
        } else if day <= 7 {
            dayString = romanDiff(7, day, string: "Non.")
        } else if day <= 15 {
            dayString = romanDiff(15, day, string: "Eid.")
        } else {
            dayString = romanDiff(32, day, string: "Kal.")
        }
    } else {
        if day == 1 {
            dayString = "Kal."
        } else if day <= 5 {
            dayString = romanDiff(5, day, string: "Non.")
        } else if day <= 13 {
            dayString = romanDiff(13, day, string: "Eid.")
        } else {
            dayString = romanDiff(monthType.rawValue + 1, day, string: "Kal.")
        }
    }
    
    return (mandatory.weekday,
            "\(dayString) [\(String(format: "%02d", day))]",
            "\(monthNames[components.month! - 1]) [\(components.month!)], \(components.year!) \(components.era! == 0 ? "BC" : "AD")",
            mandatory.time)
}

func getMayanTuple(date: AbsoluteDate) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(time: date, componentsSource: .earth))
    
    // Seconds since August 11, -3113 in Gregorian calendar
    let (mayan, _) = interval(date: date, absoluteTime: .seconds(-161363059200)).timeComponents
    let days: [Int64] = [2880000, 144000, 7200, 360, 20, 1]
    let divisors: [Int64] = days.map { $0 * Int64(one_day) }
    let components = multiplediv(mayan, divisors)
    let out = components[0...(divisors.count - 1)]
        .map{ String(format: "%02d", Int($0)) }
    
    return (mandatory.weekday,
            out[out.count - 1],
            String(out[0..<(out.count - 1)].joined(separator: ".")),
            mandatory.time)
}

func getBabylonTuple(date: AbsoluteDate) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(time: date, componentsSource: .earth))
    let convDate = babylonTupleInternal(date)
    return (mandatory.weekday,
            String(format: "%02d", convDate.0),
            "\(convDate.2) [\(convDate.1)], \(convDate.5) SE",
            mandatory.time)
}

func getSumerianTuple(date: AbsoluteDate) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(time: date, componentsSource: .earth))
    let convDate = babylonTupleInternal(date)
    return (mandatory.weekday,
            String(format: "%02d", convDate.0),
            "\(convDate.3) [\(convDate.1)], \(convDate.4) AN",
            mandatory.time)
}

func getBahaiTuple(date: AbsoluteDate) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(time: date, componentsSource: .earth))
    
    let year = date.getGregorianYear()
    let dayOfYear = date.getDayOfGregorianYear()
    
    var bahaiYear = year
    var bahaiDOY = dayOfYear
    var offset = 31 + 28 + 21 + (gregorianLeapYear(bahaiYear) ? 1 : 0) + bahaiDeferredYear(bahaiYear)
    
    while bahaiDOY < offset {
        // It's actually the previous year
        bahaiYear -= 1
        bahaiDOY += gregorianLeapYear(bahaiYear) ? 366 : 365
        offset = 31 + 28 + 21 + (gregorianLeapYear(bahaiYear) ? 1 : 0) + bahaiDeferredYear(bahaiYear)
    }
    
    bahaiDOY -= offset
    
    let month = ["Bahá", "Jalál", "Jamál", "ʻAẓamat", "Núr",
                 "Raḥmat", "Kalimát", "Kamál", "Asmáʼ", "ʻIzzat",
                 "Mas͟híyyat", "ʻIlm", "Qudrat", "Qawl", "Masáʼil",
                 "S͟haraf", "Sulṭán", "Mulk", "Ayyám-i-Há", "ʻAláʼ"]
    var bahaiMonth = bahaiDOY / 19
    var bahaiDay = (bahaiDOY % 19) + 1
    
    // Intercalary month handling
    if bahaiMonth >= 18 {
        bahaiDay += (bahaiMonth - 18) * 19
        bahaiMonth = 18
        
        let ayyamiha = bahaiLeapYear(year) ? 5 : 4
        if bahaiDay > ayyamiha {
            bahaiMonth += 1
            bahaiDay -= ayyamiha
        }
    }
    
    return (mandatory.weekday,
            String(format: "%02d", bahaiDay),
            "\(month[bahaiMonth]) [\(bahaiMonth + 1)], \(bahaiYear - 1843) BE",
            mandatory.time)
}

func getMarsSecondsTuple(date: AbsoluteDate) -> CalendarTuple {
    let components = getMarsSecondsDateComponents(date: date)
    let mandatory = tupleMandatoryFormat(components: components, componentsSource: .marsSeconds)
    return (mandatory.weekday,
            format(value: components.day!),
            "Airy Mean Time",
            mandatory.time)
}

func getMarsTuple(date: AbsoluteDate) -> CalendarTuple {
    let components = getMarsDateComponents(date: date)
    let mandatory = tupleMandatoryFormat(components: components, componentsSource: .mars)
    return (mandatory.weekday,
            format(value: components.day!),
            "Airy Mean Time",
            mandatory.time)
}

func calendarTupleString(_ tuple: CalendarTuple, hideMidnight: Bool = false) -> String {
    var ret = "\(tuple.weekday), \(tuple.day) \(tuple.month)"
    if !hideMidnight || tuple.time != timeFormatter(hour: 0, minute: 0, second: 0, nanosecond: 0) {
        ret += " @ \(roundedTimeFormatter(string: tuple.time, digits: 6))"
    }
    return ret
}
