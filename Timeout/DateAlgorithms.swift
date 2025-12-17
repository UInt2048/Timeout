//
//  DateAlgorithms.swift
//  AnalogClock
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

func formatDate(formatter: DateFormatter, date: AbsoluteDate, args: [String]) -> [String] {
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
    var calendar = Calendar(identifier: .iso8601) //Calendar.current
    if let identifier = identifier {
        calendar = Calendar(identifier: identifier)
    }
    calendar.timeZone = TimeZone.GMT
    calendar.locale = Locale.autoupdatingCurrent
    return calendar
}

func uptime(reference: AbsoluteDate) -> Duration {
    var boottime = timeval()
    var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
    var size = MemoryLayout<timeval>.stride

    if (sysctl(&mib, 2, &boottime, &size, nil, 0) != -1 && boottime.tv_sec != 0) {
        let bootTime: Duration = .seconds(boottime.tv_sec) + .microseconds(boottime.tv_usec)
        let now = reference.absoluteTime + .seconds(978307200)
        return now - bootTime
    }
    return .zero
}

func getIntervalRemainder(interval: Duration) -> (days: Int64, remainder: Duration) {
    let (seconds, attoseconds) = interval.timeComponents
    let days = seconds / Int64(one_day)
    let time = mod(seconds, Int64(one_day))

    return (days, Duration(secondsComponent: time, attosecondsComponent: attoseconds))
}

func gregorianLeapYear(_ Y: Int) -> Bool {
    mod(Y, 100) == 0 ? mod(Y, 400) == 0 : mod(Y, 4) == 0
}

func subtractDate(_ a: AbsoluteDate, _ b: AbsoluteDate) -> Duration {
    a.absoluteTime - b.absoluteTime
}

func interval(date: AbsoluteDate, absoluteTime: AbsoluteTime) -> Duration {
    date.absoluteTime - absoluteTime
}

func getJulianDayNumberInterval(date: AbsoluteDate) -> Duration {
    interval(date: date, absoluteTime: .seconds(-211845067200))
}

func getJulianDayNumber(date: AbsoluteDate) -> (days: Int64, remainder: Duration) {
    getIntervalRemainder(interval: getJulianDayNumberInterval(date: date))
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

typealias CalendarGenerator = (AbsoluteDate) -> CalendarTuple

func calendarGenerator(identifier: Calendar.Identifier) -> CalendarGenerator {
    { (date: AbsoluteDate) -> CalendarTuple in getCalendarTuple(date: date, identifier: identifier) }
}

func epochString(date: AbsoluteDate, generator: CalendarGenerator) -> String {
    let calendarTuple = generator(date)
    let localTuple = getCalendarTuple(date: date, identifier: .iso8601)
    return "\(calendarTupleString(calendarTuple, hideMidnight: true)) =\n\(calendarTupleString(localTuple, hideMidnight: true))"
}

func epochAssert(tuple: CalendarTuple, generator: CalendarGenerator, absoluteDate date: AbsoluteDate, absoluteDate2 date2: AbsoluteDate, closestDate close: Date? = nil) {
    precondition(date == date2)
    if let closeDate = close {
        precondition(date.closestDate == closeDate)
    }
    let generated = generator(date)
    precondition(generated.weekday == tuple.weekday)
    precondition(generated.day == tuple.day)
    precondition(generated.month == tuple.month)
    precondition(generated.time == tuple.time)
}

func epochLabel(reference: AbsoluteDate, absoluteDate date: AbsoluteDate, absoluteDate2 date2: AbsoluteDate, closestDate close: Date? = nil, absoluteTime: AbsoluteTime? = nil) -> String {
    precondition(date == date2)
    if let closeDate = close {
        precondition(date.closestDate == closeDate)
    }
    if let absolute = absoluteTime {
        precondition(date == AbsoluteDate(absoluteTime: absolute))
    }
    let localTuple = getCalendarTuple(date: date, identifier: .iso8601)
    return "Time \(reference < date ? "to" : "since") \(calendarTupleString(localTuple, hideMidnight: true))"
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
