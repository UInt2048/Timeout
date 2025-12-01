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
        let now = reference.timeIntervalSinceReferenceDate + .seconds(978307200)
        return now - bootTime
    }
    return .zero
}

func getContinuousTimeInterval(ticks: UInt64) -> TimeInterval {
    var s_timebase_info = mach_timebase_info_data_t()
    mach_timebase_info(&s_timebase_info)
    let corrected : UInt64 = ticks * UInt64(s_timebase_info.numer) / UInt64(s_timebase_info.denom)
    return TimeInterval(corrected) / 1e9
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
    a.timeIntervalSinceReferenceDate - b.timeIntervalSinceReferenceDate
}

func interval(date: AbsoluteDate, absoluteTime: AbsoluteTime) -> Duration {
    date.timeIntervalSinceReferenceDate - absoluteTime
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
    assert(date == date2)
    if let closeDate = close {
        assert(date.closestDate == closeDate)
    }
    let generated = generator(date)
    assert(generated.weekday == tuple.weekday)
    assert(generated.day == tuple.day)
    assert(generated.month == tuple.month)
    assert(generated.time == tuple.time)
}

func epochLabel(reference: AbsoluteDate, absoluteDate date: AbsoluteDate, absoluteDate2 date2: AbsoluteDate, closestDate close: Date? = nil, absoluteTime: AbsoluteTime? = nil) -> String {
    assert(date == date2)
    if let closeDate = close {
        assert(date.closestDate == closeDate)
    }
    if let absolute = absoluteTime {
        assert(date == AbsoluteDate(timeIntervalSinceReferenceDate: absolute))
    }
    let localTuple = getCalendarTuple(date: date, identifier: .iso8601)
    return "Time \(reference < date ? "to" : "since") \(calendarTupleString(localTuple, hideMidnight: true))"
}

// ΔT = TT - UT1
func getDeltaT(date: AbsoluteDate) -> Duration {
    func getTTOffsetFromTAI() -> Duration {
        // Does not change: TT = TAI + 32.184 s
        .seconds(32) + .milliseconds(184)
    }
    
    // Note to all time lords: Obtain IERS bulletins from https://datacenter.iers.org/bulletins.php
    
    // From IERS Bulletin C, last adjustment effective 2017 January 1, 0h UTC
    func getUTCOffsetFromTAI(date: AbsoluteDate) -> Duration {
        // Announced in C 52 ... C 70
        if date >= setGregorianDate(2017, 1, 1, hour: 0) {
            return .seconds(37) * -1
        }
        // Announced in C 49 ... C 52
        if date >= setGregorianDate(2015, 7, 1, hour: 0) {
            return .seconds(36) * -1
        }
        // Announced in C 43 ... C 49
        if date >= setGregorianDate(2012, 7, 1, hour: 0) {
            return .seconds(35) * -1
        }
        // Announced in C ? ... C 43
        if date >= setGregorianDate(2009, 1, 1, hour: 0) {
            return .seconds(34) * -1
        }
        // TODO: Get the rest of these
        return .zero
    }
    
    // From IERS Bulletin D, last adjustment effective 10 July 2025, 0h UTC
    // DUT1 = UT1 - UTC
    func getDUT1() -> Duration {
        .milliseconds(100)
        // TODO: Get the rest of these
    }
    
    return getTTOffsetFromTAI() - getUTCOffsetFromTAI(date: date) - getDUT1()
}
