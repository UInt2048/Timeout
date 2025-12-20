//
//  CalendarTuple.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation
import BigNum

struct CalendarTuple: CustomStringConvertible {
    let weekday: String
    let day: String
    let month: String
    let time: String
    
    init(_ weekday: String, _ day: String, _ month: String, _ time: String) {
        self.weekday = weekday
        self.day = day
        self.month = month
        self.time = time
    }
    
    func toString(hideMidnight: Bool = false) -> String {
        var ret = "\(self.weekday), \(self.day) \(self.month)"
        if !hideMidnight || self.time != timeFormatter(hour: 0, minute: 0, second: 0, fraction: 0) {
            ret += " @ \(truncatedTimeFormatter(string: self.time, digits: 9))"
        }
        return ret
    }
    
    var description: String {
        toString(hideMidnight: false)
    }
}

func getCalendarTuple(date: any AbsoluteDateProtocol, identifier: Calendar.Identifier) -> CalendarTuple {
    let components = getComponents(date, componentsSource: .earth, identifier: identifier)
    return getCalendarTuple(components: components, identifier: identifier)
}

func getCalendarTuple(components: BigDateComponents, identifier: Calendar.Identifier) -> CalendarTuple {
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
    
    let dayString = components.day != nil ? "\(components.day!)" : "-"
    let monthString = components.month != nil ? "\(month) [\(monthNumber)]" : "-"
    let yearString = components.year != nil ? "\(format(value: components.year!))" : "-"
    let eraString = components.era != nil ? "\(era)" : "-"
    
    return CalendarTuple(mandatory.weekday,
                         dayString,
                         "\(monthString), \(yearString) \(eraString)",
                         mandatory.time)
}

func getJulianTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let monthNames: [String] = ["Martius", "Aprilis", "Maius",
                                "Iunius", "Quintilis", "Sextilis",
                                "September", "October", "November",
                                "December", "Ianuarius", "Februarius"]
    
    let components = getJulianDateComponents(date)
    let mandatory = tupleMandatoryFormat(components: components, identifier: "julian", componentsSource: .earth)
    
    return CalendarTuple(mandatory.weekday,
                         "\(String(format: "%02d", Int(components.day!)))",
                         "\(monthNames[components.month! - 1]) [\(components.month!)], \(format(value: components.year!)) \(components.era! == 0 ? "BC" : "AD")",
                         mandatory.time)
}

func getJulianTuple2(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let monthNames: [String] = ["Martius", "Aprilis", "Maius",
                                "Iunius", "Quintilis", "Sextilis",
                                "September", "October", "November",
                                "December", "Ianuarius", "Februarius"]
    
    let components = getJulianDateComponents(date)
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
    
    let day = Int(components.day!)
    let monthType = monthTypes[components.month! - 1]
    var dayString: String
    var isNextMonth = false
    
    if (monthType == .formerLong31) {
        if day == 1 {
            dayString = "Kal."
        } else if day <= 7 {
            dayString = romanDiff(7, day, string: "Non.")
        } else if day <= 15 {
            dayString = romanDiff(15, day, string: "Eid.")
        } else {
            isNextMonth = true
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
            isNextMonth = true
            dayString = romanDiff(monthType.rawValue + 1, day, string: "Kal.")
        }
    }
    
    var month = components.month!
    var year = components.year!
    var era = components.era!
    
    if isNextMonth {
        month += 1
        if month > 12 {
            month -= 12
            year += era == 1 ? 1 : -1
            // The year after 1 BC is 1 AD
            if year == 0 {
                year = 1
                era = 1
            }
        }
    }
    
    return CalendarTuple(mandatory.weekday,
                         "\(dayString) [\(day)]",
                         "\(monthNames[month - 1]) [\(month)], \(format(value: year)) \(era == 0 ? "BC" : "AD")",
                         mandatory.time)
}

func getMayanTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(date, componentsSource: .earth))
    
    // Seconds since August 11, -3113 in Gregorian calendar
    let mayan: BigDuration = date as! CFAbsoluteDate -!? .seconds(-161363059200)
    let days: [DurationInteger] = [2880000, 144000, 7200, 360, 20, 1]
    let divisors: [DurationInteger] = days.map { $0 * DurationInteger(86400) }
    let components = multiplediv(mayan.timeComponents.seconds, divisors)
    let out = components[0...(divisors.count - 1)]
        .map{ String(format: "%02d", Int($0)) }
    
    return CalendarTuple(mandatory.weekday,
                         out[out.count - 1],
                         String(out[0..<(out.count - 1)].joined(separator: ".")),
                         mandatory.time)
}

func getBabylonTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(date, componentsSource: .earth))
    let convDate = babylonTupleInternal(date as! CFAbsoluteDate)
    return CalendarTuple(mandatory.weekday,
                         String(format: "%02d", convDate.0),
                         "\(convDate.2) [\(convDate.1)], \(format(value: convDate.5)) SE",
                         mandatory.time)
}

func getSumerianTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(date, componentsSource: .earth))
    let convDate = babylonTupleInternal(date as! CFAbsoluteDate)
    return CalendarTuple(mandatory.weekday,
                         String(format: "%02d", convDate.0),
                         "\(convDate.3) [\(convDate.1)], \(format(value: convDate.4)) AN",
                         mandatory.time)
}

func getBahaiTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let mandatory = tupleMandatoryFormat(components: getComponents(date, componentsSource: .earth))
    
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
    
    return CalendarTuple(mandatory.weekday,
                         String(format: "%02d", bahaiDay),
                         "\(month[bahaiMonth]) [\(bahaiMonth + 1)], \(format(value: bahaiYear - 1843)) BE",
                         mandatory.time)
}

func getMarsSecondsTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let components = getMarsSecondsDateComponents(date: date)
    let mandatory = tupleMandatoryFormat(components: components, componentsSource: .marsSeconds)
    return CalendarTuple(mandatory.weekday,
                         format(value: components.day!),
                         "Airy Mean Time",
                         mandatory.time)
}

func getMarsTuple(date: any AbsoluteDateProtocol) -> CalendarTuple {
    let components = getMarsDateComponents(date: date)
    let mandatory = tupleMandatoryFormat(components: components, componentsSource: .mars)
    return CalendarTuple(mandatory.weekday,
                         format(value: components.day!),
                         "Airy Mean Time",
                         mandatory.time)
}

