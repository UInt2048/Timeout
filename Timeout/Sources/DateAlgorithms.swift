//
//  DateAlgorithms.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/23.
//

import Foundation

func floatdiv(_ x: Double, _ y: Double) -> (q: Double, r: Double) {
    var q1 = (x/y).rounded(.towardZero)
    var r1 = x.truncatingRemainder(dividingBy: y)
    
    if r1 < 0 {
        r1 += y
        q1 -= 1
    }
    
    return (q1, r1)
}

func floatdiv(_ x: Int64, _ y: Int64) -> (q: Int64, r: Int64) {
    var (q, r) = x.quotientAndRemainder(dividingBy: y)
    if r < 0 {
        r += y
        q -= 1
    }
    
    return (q, r)
}

func multiplediv(_ x: Double, _ y: [Double]) -> [Double] {
    var result: [Double] = []
    var remainder = x
    for d in y {
        let (q, r) = floatdiv(remainder, d)
        result.append(q)
        remainder = r
    }
    
    result.append(remainder)
    return result
}

func multiplediv(_ x: Int64, _ y: [Int64]) -> [Int64] {
    var result: [Int64] = []
    var remainder = x
    for d in y {
        let (q, r) = floatdiv(remainder, d)
        result.append(q)
        remainder = r
    }
    
    result.append(remainder)
    return result
}

func getFormatter(digits: Int, supress: Bool = false) -> NumberFormatter {
    let ffloat = NumberFormatter()
    ffloat.numberStyle = .decimal
    ffloat.locale = .current
    ffloat.minimumFractionDigits = digits
    ffloat.maximumFractionDigits = digits
    if supress { ffloat.minimumIntegerDigits = 0 }
    return ffloat
}

func format(value: any Numeric, digits: Int = 0, supress: Bool = false) -> String {
    getFormatter(digits: digits, supress: supress).string(for: value)!
}

func formatDate(formatter: DateFormatter, date: CFAbsoluteDate, args: [String]) -> [String] {
    args.map {
        formatter.dateFormat = $0
        return formatter.string(from: date.closestDate)
    }
}

typealias MandatoryComponents = (weekday: String, time: String)

func timeFormatter(hour: Int, minute: Int, second: Int, nanosecond: Int) -> String {
    String(format: "%02d:%02d:%02d.%09d", hour, minute, second, nanosecond)
}

func roundedTimeFormatter(string: String, digits precision: Int) -> String {
    let a = string.split(separator: ".")
    let fraction = Double(a[1])!
    if fraction == 0 {
        return String(a[0])
    }
    let result = (fraction / pow(10, Double(9 - precision))).rounded(.towardZero)
    return String(format: "%@.%0\(precision)d", String(a[0]), Int(result))
}

func roundedTimeFormatter(components: DateComponents, digits: Int) -> String {
    roundedTimeFormatter(string: timeFormatter(hour: components.hour!,
                                               minute: components.minute!,
                                               second: components.second!,
                                               nanosecond: components.nanosecond!), digits: digits)
}

func tupleMandatoryFormat(components: DateComponents, identifier: Any? = nil, componentsSource: ComponentsSource = .earth) -> MandatoryComponents {
    
    let marsDays = ["Sol Solis", "Sol Lunae", "Sol Martis", "Sol Mercurii", "Sol Jovis", "Sol Veneris", "Sol Saturni"]
    let earthDays = getUTCCalendar(identifier: identifier as? Calendar.Identifier ?? .gregorian).weekdaySymbols
    let weekdays = componentsSource == .earth ? earthDays : marsDays
    
    // Weekday units are the numbers 1 through n, where n is the number of days in the week.
    let weekdayNumber = (components.weekday ?? 1) - 1
    return (weekdays[safe: weekdayNumber] ?? String(format: "%02d", weekdayNumber),
            timeFormatter(hour: components.hour ?? 0, minute: components.minute ?? 0, second: components.second ?? 0, nanosecond: components.nanosecond ?? 0))
}

func getUTCCalendar(identifier: Calendar.Identifier? = nil) -> Calendar {
    var calendar = Calendar(identifier: identifier ?? .iso8601) //Calendar.current
    calendar.timeZone = TimeZone.GMT
    calendar.locale = Locale.autoupdatingCurrent
    return calendar
}

func getTAICalendar(absoluteTAI: any AbsoluteDateProtocol, identifier: Calendar.Identifier? = nil) -> Calendar {
    var calendar = Calendar(identifier: identifier ?? .iso8601) //Calendar.current
    calendar.timeZone = TimeZone.TAI(date: absoluteTAI)
    calendar.locale = Locale.autoupdatingCurrent
    return calendar
}

func uptime<T: AbsoluteDateProtocol>(reference: T) -> Duration {
    var boottime = timeval()
    var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
    var size = MemoryLayout<timeval>.stride

    if (sysctl(&mib, 2, &boottime, &size, nil, 0) != -1 && boottime.tv_sec != 0) {
        let bootTime: POSIXDuration = .seconds(boottime.tv_sec) + .microseconds(boottime.tv_usec)
        let bootDate = T.posixNonLeap(bootTime)
        return reference - bootDate
    }
    return .zero
}

func gregorianLeapYear(_ Y: Int) -> Bool {
    mod(Y, 100) == 0 ? mod(Y, 400) == 0 : mod(Y, 4) == 0
}

typealias IntervalRemainder = (days: Int64, remainder: Duration)

private func getIntervalRemainder(_ date: any AbsoluteDateProtocol) -> IntervalRemainder {
    switch date {
    case let absoluteCF as CFAbsoluteDate:
        let (days, remainder) = absoluteCF /!? .seconds(86400)
        return (days, remainder)
    case let absoluteTAI as TAIAbsoluteDate:
        let (days, remainder) = absoluteTAI /? .seconds(86400)
        return (days, remainder)
    default:
        preconditionFailure()
    }
}

// Epoch is JD 0 (January 1, 4713 BC) at 12:00:00
func getJDNDuration(_ date: any AbsoluteDateProtocol) -> Duration {
    switch date {
    case let absoluteCF as CFAbsoluteDate:
        return absoluteCF -!? .seconds(-211845067200)
    case let absoluteTAI as TAIAbsoluteDate:
        return absoluteTAI -? .seconds(-211845067200)
    default:
        preconditionFailure()
    }
}

func getJulianDayNumber(_ date: any AbsoluteDateProtocol) -> IntervalRemainder {
    switch date {
    case let absoluteCF as CFAbsoluteDate:
        return getIntervalRemainder(absoluteCF -! .seconds(-211845067200))
    case let absoluteTAI as TAIAbsoluteDate:
        return getIntervalRemainder(absoluteTAI - .seconds(-211845067200))
    default:
        preconditionFailure()
    }
}

// Epoch is November 17, 1858 at 00:00:00
func getMJDDuration(_ date: any AbsoluteDateProtocol) -> Duration {
    switch date {
    case let absoluteCF as CFAbsoluteDate:
        return absoluteCF -!? .seconds(-4485024000)
    case let absoluteTAI as TAIAbsoluteDate:
        return absoluteTAI -? .seconds(-4485024000)
    default:
        preconditionFailure()
    }
}

func getModifiedJulianDayNumber(_ date: any AbsoluteDateProtocol) -> IntervalRemainder {
    switch date {
    case let absoluteCF as CFAbsoluteDate:
        return getIntervalRemainder(absoluteCF -! .seconds(-4485024000))
    case let absoluteTAI as TAIAbsoluteDate:
        return getIntervalRemainder(absoluteTAI - .seconds(-4485024000))
    default:
        preconditionFailure()
    }
}

func mod(_ n: Int, _ m: Int) -> Int {
    return ((n % m) + m) % m
}

func mod(_ n: Int64, _ m: Int64) -> Int64 {
    return ((n % m) + m) % m
}

func setDate(_ year: Int, _ month: Int, _ day: Int, hour: Int, minute: Int = 0, second: Int = 0, nanosecond: Int = 0, offsetDays: Int = 0) -> Date {
    let calendar = getUTCCalendar()
    let components = DateComponents(year: year, month: month, day: day + offsetDays, hour: hour, minute: minute, second: second, nanosecond: nanosecond)
    return calendar.date(from: components)!
}


typealias CalendarGenerator = (any AbsoluteDateProtocol) -> CalendarTuple

func calendarGenerator(identifier: Calendar.Identifier) -> CalendarGenerator {
    { (date: any AbsoluteDateProtocol) -> CalendarTuple in getCalendarTuple(date: date, identifier: identifier) }
}

func epochString(date: any AbsoluteDateProtocol, generator: CalendarGenerator) -> String {
    let calendarTuple = generator(date)
    let localTuple = getCalendarTuple(date: date, identifier: .iso8601)
    return "\(calendarTuple.toString(hideMidnight: true)) =\n\(localTuple.toString(hideMidnight: true))"
}

func epochAssert<T: AbsoluteDateProtocol>(tuple: CalendarTuple, generator: CalendarGenerator,
                                          _ date: T, _ date2: T, _ closestDate: Date? = nil) {
    precondition(date == date2)
    if let closestDate = closestDate {
        precondition(date.closestDate == closestDate)
    }
    let generated = generator(date)
    precondition(generated.weekday == tuple.weekday, { "\(generated.weekday), \(tuple.weekday)" }())
    precondition(generated.day == tuple.day, { "\(generated.day), \(tuple.day)" }())
    precondition(generated.month == tuple.month, { "\(generated.month), \(tuple.month)" }())
    precondition(generated.time == tuple.time, { "\(generated.time), \(tuple.time)" }())
}

func epochLabel(reference: CFAbsoluteDate,
                _ date: CFAbsoluteDate,
                _ date2: CFAbsoluteDate,
                _ closestDate: Date? = nil,
                durationCF duration: CFAbsoluteDuration? = nil) -> String {
    precondition(date == date2)
    if let closestDate = closestDate {
        precondition(date.closestDate == closestDate)
    }
    if let duration = duration {
        precondition(date.representation == duration)
    }
    let localTuple = getCalendarTuple(date: date, identifier: .iso8601)
    return "Time \(reference < date ? "to" : "since") \(localTuple.toString(hideMidnight: true))"
}


func format(duration: Duration) -> String {
    let (s, a) = duration.components
    let n = a / 1_000_000_000
    let seconds = "\(s) second\(s == 1 ? "" : "s")"
    let nanoseconds = "\(format(value: n)) nanosecond\(a == 1_000_000_000 ? "" : "s")"
    
    if a == 0 {
        return seconds
    }
    if s == 0 {
        return nanoseconds
    }
    return "\(seconds), \(nanoseconds)"
}

enum ComponentsSource {
    case mars
    case marsSeconds
    case earth
    
    init(identifier: Any? = nil) {
        switch (identifier as? String) {
        case "mars":
            self = .mars
        case "marsseconds":
            self = .marsSeconds
        default:
            self = .earth
        }
    }
}

func getComponents(_ date: any AbsoluteDateProtocol, componentsSource: ComponentsSource, identifier: Any? = Calendar.Identifier.iso8601) -> DateComponents {
    var components: DateComponents
    switch componentsSource {
    case .mars:
        return getMarsDateComponents(date: date)
    case .marsSeconds:
        return getMarsSecondsDateComponents(date: date)
    case .earth:
        let id = identifier as? Calendar.Identifier
        guard id != .iso8601 else {
            return getGregorianDateComponents(date)
        }
        
        let calendar = getUTCCalendar(identifier: id)
        
        switch date {
        case let absoluteCF as CFAbsoluteDate:
            return calendar.dateComponents(in: TimeZone.GMT, from: absoluteCF.closestDate)
        case let absoluteTAI as TAIAbsoluteDate:
            components = calendar.dateComponents(in: TimeZone.GMT,
                                                 from: absoluteTAI.closestDate.addingTimeInterval(DeltaT.global.getDTAI(date: absoluteTAI).nearestTimeInterval))
            components.timeZone = TimeZone.TAI(date: absoluteTAI)
            return components
        default:
            preconditionFailure()
        }
    }
}
