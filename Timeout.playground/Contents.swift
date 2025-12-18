import Foundation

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

func printClock(_ title: String, _ subtitle: String, _ clock: String) {
    print("\(title)\n\(String(repeating: "=", count: 30))\n\(subtitle)\n\(clock)\n")
}

let deltas: [BigDuration] = [.seconds(-2), .seconds(-1), .seconds(0), .seconds(1), .seconds(2)]

for delta in deltas {
    
    let nowCF: CFAbsoluteDate = gregorianCF(2017, 1, 1, .zero, hour: 0, minute: 0, second: 0) + delta
    var nowTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: nowCF)
    }
    
    print("\(String(repeating: "-", count: 30))\nCurrent time is: \(nowCF)\n\(String(repeating: "-", count: 30))")
    
    let viewNumber = 2
    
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
        
    default:
        print("Unimplemented")
    }
}
