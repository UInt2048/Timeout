import Foundation
import BigNum

@MainActor
func describeType<T: AbsoluteDateProtocol>(date: T) -> String {
    switch date {
    case _ as CFAbsoluteDate:
        return "UTC"
    case let date as OffsetAbsoluteDate:
        return "(Offset UTC + \(date.offset))"
    case _ as TAIAbsoluteDate:
        return "TAI"
    default:
        return "\(T.self)"
    }
}

@MainActor
func createClockInternal<T: AbsoluteDateProtocol>(delta: BigDuration,
                                                  date: T,
                                                  identifier: Any? = nil) -> String {
    let componentsSource = ComponentsSource(identifier: identifier)
    let color = getThemeColor(date: date + delta, componentsSource: componentsSource)
    let components = getComponents(date + delta, componentsSource: componentsSource)
    let type = describeType(date: date)
    
    return "\(getCalendarTuple(components: components, identifier: identifier as? Calendar.Identifier ?? .iso8601)) [\(color)] (\(type) + \(delta))"
}

@MainActor
func CFClock(title: String, subtitle: String,
             delta: BigDuration,
             absoluteCF date: CFAbsoluteDate,
             identifier: Any? = nil) {
    let clock = createClockInternal(delta: delta, date: date, identifier: identifier)
    printClock(title, subtitle, clock)
}

@MainActor
func OffsetClock(title: String, subtitle: String,
                 delta: BigDuration,
                 absoluteOffset date: OffsetAbsoluteDate,
                 identifier: Any? = nil) {
    let clock = createClockInternal(delta: delta, date: date, identifier: identifier)
    printClock(title, subtitle, clock)
}

@MainActor
func TAIClock(title: String, subtitle: String,
             delta: BigDuration,
             absoluteTAI date: TAIAbsoluteDate,
             identifier: Any? = nil) {
    let clock = createClockInternal(delta: delta, date: date, identifier: identifier)
    printClock(title, subtitle, clock)
}

@MainActor
func createIntervalClock<T: AbsoluteDateProtocol>(interval: BigDuration, date: T) -> String {
    let (days, time) = interval /? .seconds(86400)
    
    let date2 = TAIAbsoluteDate(date)
    let (_, delta) = (interval -? date2) /? .seconds(86400)
    let clock = createClockInternal(delta: delta, date: date2)
    
    return "\(days) days, \(time)\n\(clock)"
}

func printClock(_ title: String, _ subtitle: String, _ clock: String) {
    print("\(title)\n\(String(repeating: "=", count: 30))\n\(subtitle)\n\(clock)\n")
}

@MainActor
func CFClock(title: String, subtitle: String,
             interval: BigDuration,
             absoluteCF date: CFAbsoluteDate,
             observesLeap valid: Bool = true) {
    let clock = createIntervalClock(interval: interval, date: date)
    printClock(title,
               "\(subtitle)\nThis interval \(valid ? "does" : "does not") observe leap seconds.",
               clock)
}

let deltas: [BigDuration] = [.seconds(-2), .seconds(-1), .seconds(0), .seconds(1), .seconds(2)]

let fixedCalendar: CFAbsoluteDate = gregorianCF(2017, 1, 1, .zero, hour: 0, minute: 0, second: 0)
let fixedAbsolute: BigDuration = BigDuration(machTicks: mach_absolute_time())
let fixedContinuous: BigDuration = BigDuration(machTicks: mach_continuous_time())

for delta in deltas {
    
    let nowCF: CFAbsoluteDate = fixedCalendar + delta
    var nowTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: nowCF)
    }
    let nowAbsolute = fixedAbsolute + delta
    let nowContinuous = fixedContinuous + delta
    
    print("\(String(repeating: "-", count: 30))\nCurrent time is: \(nowCF)\n\(String(repeating: "-", count: 30))")
    
    let viewNumber = 4
    
    switch viewNumber {
    case 1:
        // UTC time
        CFClock(title: "Coordinated Universal Time (UTC)",
                subtitle: "Civil time used for other clocks\n" +
                "Timezone data version: \(LeapSecond.tzVersion)",
                delta: .zero,
                absoluteCF: nowCF)
        
        // UT1 time
        let (dUT1, dUT1Source) = DeltaT.global.getDUT1(date: nowCF)
        CFClock(title: "Universal Time (UT1)",
                subtitle: "Time computed from Earth Rotation Angle (\(dUT1Source.rawValue))\n" +
                "DUT1 = UT1 - UTC = \(format(duration: dUT1))",
                delta: dUT1,
                absoluteCF: nowCF)
        
        // TAI time
        let dTAI = DeltaT.global.getDTAI(date: nowCF)
        TAIClock(title: "International Atomic Time (TAI)",
                 subtitle: "Time given by atomic clocks corrected for time dilation\n" +
                 "DTAI = TAI - UTC = \(format(duration: dTAI))",
                 delta: .zero,
                 absoluteTAI: nowTAI)
        
        // TT time
        let deltaT = DeltaT.global.getDeltaT(date: nowCF).duration
        TAIClock(title: "Terrestrial Time",
                 subtitle: "Time free of all rotation irregularities (TAI + 32.184 seconds)\n" +
                 "ΔT = TT - UT1: \(format(duration: deltaT))",
                 delta: .milliseconds(32184),
                 absoluteTAI: nowTAI)
        
    case 2:
        // TAI time
        TAIClock(title: "GPS time",
                 subtitle: "Current time used for GPS (TAI - 19 seconds)",
                 delta: .seconds(-19),
                 absoluteTAI: nowTAI)
        
        // Local time
        let offset = TimeZone.current.secondsFromGMT(for: nowCF.closestDate)
        OffsetClock(title: "Current local time",
                    subtitle: "Now, adjusted to your time zone",
                    delta: .zero,
                    absoluteOffset: nowCF.asOffset(.seconds(offset)))
        
        // Overflow
        CFClock(title: "2³² non-leap seconds earlier",
                subtitle: "Now, if 2038/2106 time bug was today",
                delta: .zero,
                absoluteCF: nowCF -! .seconds(4294967296))
        
        // Underflow
        CFClock(title: "2³² non-leap seconds later",
                subtitle: "Reverse of time rollover bug",
                delta: .zero,
                absoluteCF: nowCF +! .seconds(4294967296))
        
    case 3:
        // Boot time
        CFClock(title: "Boot time",
                subtitle: "Time of last boot",
                delta: -uptime(reference: nowCF),
                absoluteCF: nowCF)
        
        // System time
        CFClock(title: "System time",
                subtitle: "Time not asleep since last boot",
                interval: nowAbsolute,
                absoluteCF: nowCF)
        // Continuous time
        CFClock(title: "Continuous time",
                subtitle: "Time since last boot + clock drift",
                interval: nowContinuous,
                absoluteCF: nowCF)
        
        // Uptime guess
        CFClock(title: "Estimated uptime",
                subtitle: "Time since last boot + user clock changes",
                interval: uptime(reference: nowCF),
                absoluteCF: nowCF)
    case 4:
        // TODO: Do these tuples need adjusted for ΔT corrections like the clocks?
        
        // Clock 1
        let _ = epochAssert(tuple: CalendarTuple("Sol Solis", "-1", "Airy Mean Time", "23:55:58.001430061434470508"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1873, 10, 17, .zero, hour: 12),
                            gregorianCF(1873, 12, 29, .zero, hour: 12),
                            setDate(1873, 12, 29, hour: 12)
        )
        let _ = epochAssert(tuple: CalendarTuple("Sol Mercurii", "44 795", "Airy Mean Time", "23:58:36.831360000000000000"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1999, 10, 24, .zero, hour: 0),
                            gregorianCF(2000, 1, 6, .zero, hour: 0),
                            setDate(2000, 1, 6, hour: 0)
        )
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44 796", "Airy Mean Time", "00:00:00.000000000000000000"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, fraction: .attoseconds(455_050_015_786_688_000)),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, fraction: .attoseconds(455_050_015_786_688_000)),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050016)
        )
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44 796", "Airy Mean Time", "00:00:00.000008271810877161"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, fraction: .nanoseconds(455058515)),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, fraction: .nanoseconds(455058515)),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
        )
        
        // Clock 2
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Solis", "-1", "Airy Mean Time", "24:35:26.592733344213312000"),
                            generator: getMarsTuple,
                            julianCF(1873, 10, 17, .zero, hour: 12),
                            gregorianCF(1873, 12, 29, .zero, hour: 12),
                            setDate(1873, 12, 29, hour: 12)
        )
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Mercurii", "44 795", "Airy Mean Time", "24:38:09.789096864213312000"),
                            generator: getMarsTuple,
                            julianCF(1999, 10, 24, .zero, hour: 0),
                            gregorianCF(2000, 1, 6, .zero, hour: 0),
                            setDate(2000, 1, 6, hour: 0)
        )
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44 796", "Airy Mean Time", "00:00:00.000000000000000000"),
                            generator: getMarsTuple,
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, fraction: .attoseconds(455_050_015_786_688_000)),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, fraction: .attoseconds(455_050_015_786_688_000)),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050016)
        )
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44 796", "Airy Mean Time", "00:00:00.000008499213312000"),
                            generator: getMarsTuple,
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, fraction: .nanoseconds(455058515)),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, fraction: .nanoseconds(455058515)),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
        )
        
        let dTT: BigDuration = .milliseconds(32184)
        
        // Mars sol date
        // A sol is 24 hours, 39 minutes, and 35.24409 seconds
        // Therefore, this clock proceeds at only 97.32443% speed
        TAIClock(title: "Mars sol date (Mars clock)",
                 subtitle: "Clock speed is 97.32443% so 1 sol = 24 h\n" +
                 epochString(date: julianCF(1999, 10, 24,
                                            hour: 0, minute: 1, second: 25,
                                            fraction: .nanoseconds(455_050_015_786_688_000)),
                             generator: getMarsSecondsTuple),
                    delta: dTT,
                    absoluteTAI: nowTAI,
                    identifier: "marsseconds")
        
        // Mars sol date
        // The analog clock has 13 hour positions:
        // 0-12 = hours 0-12, then 1-12 = hours 13-24
        TAIClock(title: "Mars sol date (Earth clock)",
                 subtitle: "1 sol = 24 h, 39 min, and 35.24409 sec\n" +
                 epochString(date: julianCF(1999, 10, 24,
                                            hour: 0, minute: 1, second: 25,
                                            fraction: .nanoseconds(455_050_015_786_688_000)),
                             generator: getMarsTuple),
                 delta: dTT,
                 absoluteTAI: nowTAI,
                 identifier: "mars")
    default:
        print(BigFloat(3652425).divided(by: BigFloat(3652500), precision: 512))

        for p in 4 ... 24 {
            let largeNumber = BigInt(10).power(p)
            let largeDate = gregorianCF(largeNumber, 7, 1, .zero)
            
            print("Gregorian: \(largeDate) = Julian: \(getJulianTuple2(date: largeDate))")
        }
    }
}


