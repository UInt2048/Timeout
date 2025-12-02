//
//  MainView.swift
//  AnalogClock
//
//  Created by Matthew Benedict on 2025/11/19.
//
   

import SwiftUI

struct MainView: View {
    @Environment(\.colorScheme) var colorScheme
    static let maxClock = 3
    static let deepNames = [["Menu"],
                            ["Now", "Local Time"],
                            ["Boot Time"],
                            ["Mars"],
                            ["Dates", "Critical Dates", "Reference Dates"],
                            ["Calendars", "Julian Calendars", "Ancient Calendars"],
                            ["Timer Test"]]
    static let icons = ["",
                        "clock.badge.questionmark",
                        "macbook.and.iphone",
                        //"sunrise",
                        "globe",
                        "timer",
                        "calendar",
                        "hourglass"]
    
    func getColors(colorScheme: ColorScheme) -> [Color] {
        [getBeigeColor(colorScheme: colorScheme),
         .red,
         .orange,
         .yellow,
         .green,
         .blue,
         .purple,
         .pink
        ]
    }

    static let flatViewNames = deepNames.reduce([], +)
    static let maxView = flatViewNames.count - 1
    
    @State private var now = AbsoluteDate()
    @State private var viewNumber = 0
    @State private var viewsLeft = 0
    
    // For button pushing view
    @State private var showDetails = false
    @State private var isWaiting = false
    @State private var pass = false
    @State private var result: Duration = .zero
    
    private static let fps: Double = 1
    private static let runLoopTimer = Timer.publish(every: 1 / fps, on: .main, in: .common)
        .autoconnect()
    
    func createClockInternal(index: Int, delta: Duration, date: AbsoluteDate, rate: Double = 1, identifier: Any? = nil) -> some View {
        let color = Binding<Color>(get: {
            getThemeColor(time: date + delta,
                          componentsSource: getComponentsSource(identifier: identifier))
        }, set: {_ in })
        
        return AnalogClockView(foregroundColor: color,
                               delta: delta,
                               rate: rate,
                               componentsSource: getComponentsSource(identifier: identifier),
                               timer: MainView.runLoopTimer)
    }

    func createClock(index: inout Int, delta: Duration,
                     date: AbsoluteDate, rate: Double = 1,
                     identifier: Any? = nil) -> some View {
        let ret = VStack {
            HStack {
                RoundedRectangle(cornerRadius: 25)
                    .fill(getBeigeColor(colorScheme: colorScheme))
                    .overlay(getAttributedText(date: date + delta,
                                               identifier: identifier))
                createClockInternal(index: index, delta: delta,
                                    date: date, rate: rate,
                                    identifier: identifier)
            }
        }
        index += 1
        return ret
    }

    func createIntervalClock(index: inout Int, date: AbsoluteDate, interval: Duration, rate: Double = 1) -> some View {
        let ret = VStack {
            HStack {
                let (days, time): (days: Int64, remainder: Duration) = getIntervalRemainder(interval: interval)
                RoundedRectangle(cornerRadius: 25)
                    .fill(getBeigeColor(colorScheme: colorScheme))
                    .overlay(getAttributedDay(days: days, time: time, interval: interval))
                let (_, delta) = getIntervalRemainder(interval: time - date.timeIntervalSinceReferenceDate)
                createClockInternal(index: index, delta: delta,
                                    date: date, rate: rate)
            }
        }
        index += 1
        return ret
    }
    
    func getViewName(_ index: Int) -> String {
        if index < 0 {
            return MainView.flatViewNames.last!
        }
        if index > MainView.maxView {
            return MainView.flatViewNames.first!
        }
        return MainView.flatViewNames[index]
    }
    
    func getDeepViewName(_ index: Int) -> String {
        MainView.deepNames[index].first!
    }
    
    func getDeepViewNumber(_ index: Int) -> Int {
        MainView.flatViewNames.firstIndex(of: getDeepViewName(index))!
    }
    
    func getDeepViewCount(_ index: Int) -> Int {
        MainView.deepNames[index].count
    }
    
    var body: some View {
        VStack {
            if viewNumber > 0 {
                HStack {
                    Button(action: {
                        viewNumber = 0
                        viewsLeft = 0
                    }) {
                        Label(getViewName(0), systemImage: "chevron.left")
                            .padding()
                            .foregroundColor(Color.blue)
                            .font(.system(size: 20))
                            .cornerRadius(10)
                    }
                    Spacer(minLength: 10)
                    if viewsLeft > 0 {
                        Button(action: {
                            viewNumber += 1
                            viewsLeft -= 1
                        }) {
                            Label(getViewName(viewNumber + 1), systemImage: "chevron.right")
                                .padding()
                                .foregroundColor(Color.blue)
                                .font(.system(size: 20))
                                .cornerRadius(10)
                        }
                    }
                }
                Text(MainView.flatViewNames[viewNumber]).font(.largeTitle)
            } else {
                Text("\n").font(.title)
                Text("Timeout").font(.largeTitle)
            }
            Spacer(minLength: 10)
            
            
            var index = 0
            
            switch (viewNumber) {
            case 0: // Home Page
                ForEach(MainView.deepNames.indices[1...],
                        id: \.self) { index in
                    Button(action: {
                        viewNumber = getDeepViewNumber(index)
                        viewsLeft = getDeepViewCount(index) - 1
                    }) {
                        Label(getDeepViewName(index), systemImage: MainView.icons[index])
                            .padding()
                            .foregroundColor(Color.black)
                            .background(getColors(colorScheme: colorScheme)[index])
                            .font(.system(size: 20))
                            .cornerRadius(10)
                    }
                }
                Spacer(minLength: 15)
            case 1: // Now
                // UTC time
                Text("Coordinated Universal Time (UTC)")
                    .font(.headline)
                Text("Civil time used for other clocks\n" +
                     "Timezone data version: \(LeapSecond.getTZVersion())")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index, delta: .seconds(0), date: now)
                
                // UT1 time
                Text("Universal Time (UT1)")
                    .font(.headline)
                let (dUT1, dUT1Source) = DeltaT.global.getDUT1(date: now)
                let dUT1C = dUT1.timeComponents
                Text("Time computed from the Earth Rotation Angle (\(dUT1Source.rawValue))\n" +
                     "DUT1 = UT1 - UTC = \(dUT1C.seconds) seconds, " +
                     "\(format(value: dUT1C.attoseconds / 1_000_000_000)) nanoseconds")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index,
                            delta: dUT1,
                            date: now)
                
                // TAI time
                Text("International Atomic Time (TAI)")
                    .font(.headline)
                let dTAI = DeltaT.global.getDTAI(date: now)
                let dTAIC = dTAI.timeComponents
                Text("Time given by atomic clocks corrected for time dilation\n" +
                     "DTAI = TAI - UTC = \(dTAIC.seconds) seconds, " +
                     "\(format(value: dTAIC.attoseconds / 1_000_000_000)) nanoseconds")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index,
                            delta: dTAI,
                            date: now)
                
                // TT time
                let deltaT = DeltaT.global.getDeltaT(date: now)
                    .duration.timeComponents
                Text("Terrestrial Time")
                    .font(.headline)
                Text("Earth-relative time free of all rotation irregularities (TAI + 32.184 seconds)\n" +
                     "ΔT = TT - UT1: \(deltaT.seconds) seconds, \(format(value: deltaT.attoseconds / 1_000_000_000)) nanoseconds")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index,
                            delta: DeltaT.global.getDTT(date: now),
                            date: now)
            case 2: // Local Time
                // TAI time
                Text("GPS time")
                    .font(.headline)
                Text("Current time used for GPS (TAI - 19 seconds)")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index,
                            delta: DeltaT.global.getDTAI(date: now) - .seconds(19),
                            date: now)
                
                // Local time
                Text("Current local time")
                    .font(.headline)
                Text("Now, adjusted to your time zone")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                let offset = TimeZone.current.secondsFromGMT(for: now.closestDate)
                createClock(index: &index, delta: .seconds(offset), date: now)
                
                // Overflow
                Text("2³² seconds earlier")
                    .font(.headline)
                Text("Now, if 2038/2106 time bug was today")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index, delta: .seconds(-4294967296), date: now)
                
                // Underflow
                Text("2³² seconds later")
                    .font(.headline)
                Text("Reverse of time rollover bug")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index, delta: .seconds(4294967296), date: now)
            
            case 3: // Boot Time
                // Boot time
                Text("Boot time")
                    .font(.headline)
                Text("Time of your device's last reboot")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createClock(index: &index, delta: uptime(reference: now) * -1,
                            date: now, rate: 0)
                
                // System time
                Text("System time")
                    .font(.headline)
                Text("Time since last boot excluding device sleep time")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: Duration(machTicks: mach_absolute_time()))
                
                // Continuous time
                Text("Continuous time")
                    .font(.headline)
                Text("System clock including device sleep time")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: Duration(machTicks: mach_continuous_time()))
                
                // Uptime guess
                Text("Estimated uptime")
                    .font(.headline)
                Text("Difference between current time and boot time")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: uptime(reference: now))
                
            case 4: // Mars
                // TODO: Do we need correction for ΔT in tuples as well?
                
                // Clock 1
                let _ = epochAssert(tuple: ("Sol Solis", "-1", "Airy Mean Time", "23:55:58.001430648"),
                                    generator: getMarsSecondsTuple(date:),
                                    absoluteDate: setJulianDate(1873, 10, 17, hour: 12),
                                    absoluteDate2: setGregorianDate(1873, 12, 29, hour: 12),
                                    closestDate: setDate(1873, 12, 29, hour: 12)
                )
                let _ = epochAssert(tuple: ("Sol Mercurii", "44,795", "Airy Mean Time", "23:58:36.831360000"),
                                    generator: getMarsSecondsTuple(date:),
                                    absoluteDate: setJulianDate(1999, 10, 24, hour: 0),
                                    absoluteDate2: setGregorianDate(2000, 1, 6, hour: 0),
                                    closestDate: setDate(2000, 1, 6, hour: 0)
                )
                let _ = epochAssert(tuple: ("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000000000"),
                                    generator: getMarsSecondsTuple(date:),
                                    absoluteDate: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455050016),
                                    absoluteDate2: setGregorianDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050016),
                                    closestDate: setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050016)
                )
                let _ = epochAssert(tuple: ("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000008271"),
                                    generator: getMarsSecondsTuple(date:),
                                    absoluteDate: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                                    absoluteDate2: setGregorianDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                                    closestDate: setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
                )
                
                // Clock 2
                let _ = epochAssert(tuple: ("Sol Solis", "-1", "Airy Mean Time", "24:35:26.592733344"),
                                    generator: getMarsTuple,
                                    absoluteDate: setJulianDate(1873, 10, 17, hour: 12),
                                    absoluteDate2: setGregorianDate(1873, 12, 29, hour: 12),
                                    closestDate: setDate(1873, 12, 29, hour: 12)
                )
                let _ = epochAssert(tuple: ("Sol Mercurii", "44,795", "Airy Mean Time", "24:38:09.789096260"),
                                    generator: getMarsTuple,
                                    absoluteDate: setJulianDate(1999, 10, 24, hour: 0),
                                    absoluteDate2: setGregorianDate(2000, 1, 6, hour: 0),
                                    closestDate: setDate(2000, 1, 6, hour: 0)
                )
                let _ = epochAssert(tuple: ("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000000000"),
                                    generator: getMarsTuple,
                                    absoluteDate: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455050564),
                                    absoluteDate2: setGregorianDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050564),
                                    closestDate: setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050564)
                )
                let _ = epochAssert(tuple: ("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000007951"),
                                    generator: getMarsTuple,
                                    absoluteDate: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                                    absoluteDate2: setGregorianDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                                    closestDate: setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
                )
                
                let dTT = DeltaT.global.getDTT(date: now)
                
                // Mars sol date
                // A sol is 24 hours, 39 minutes, and 35.24409 seconds
                // Therefore, this clock proceeds at only 97.32443% speed
                Text("Mars sol date (Mars clock)")
                    .font(.headline)
                Text("Clock speed is 97.32443% so 1 sol = 24 h")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                
                Text(epochString(date: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455050016),
                                 generator: getMarsSecondsTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                 
                createClock(index: &index,
                            delta: dTT,
                            date: now,
                            rate: 1 / solDayRatio,
                            identifier: "marsseconds")
                
                // Mars sol date
                // The analog clock has 13 hour positions:
                // 0-12 = hours 0-12, then 1-12 = hours 13-24
                Text("Mars sol date (Earth clock)")
                    .font(.headline)
                Text("1 sol = 24 h, 39 min, and 35.24409 sec")
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                
                Text(epochString(date: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455050564),
                                 generator: getMarsTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                
                createClock(index: &index,
                            delta: dTT,
                            date: now,
                            identifier: "mars")
                
                // Asserts before increased precision
                /*
                let _ = epochAssert(tuple: ("Sol Solis", "-1", "Airy Mean Time", "23:55:51.597835972"),
                                    generator: getMarsSecondsTuple(date:),
                                    date: setJulianDate(1873, 10, 17, hour: 12),
                                    date2: setDate(1873, 12, 29, hour: 12)
                )
                let _ = epochAssert(tuple: ("Sol Mercurii", "44,795", "Airy Mean Time", "23:58:36.831359863"),
                                    generator: getMarsSecondsTuple(date:),
                                    date: setJulianDate(1999, 10, 24, hour: 0),
                                    date2: setDate(2000, 1, 6, hour: 0)
                )
                let _ = epochAssert(tuple: ("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000008106"),
                                    generator: getMarsSecondsTuple(date:),
                                    date: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                                    date2: setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
                )
                let _ = epochAssert(tuple: ("Sol Solis", "-1", "Airy Mean Time", "24:35:20.012950017"),
                                    generator: getMarsTuple(date:),
                                    date: setJulianDate(1873, 10, 17, hour: 12),
                                    date2: setDate(1873, 12, 29, hour: 12)
                )
                let _ = epochAssert(tuple: ("Sol Mercurii", "44,795", "Airy Mean Time", "24:38:09.788950366"),
                                    generator: getMarsTuple(date:),
                                    date: setJulianDate(1999, 10, 24, hour: 0),
                                    date2: setDate(2000, 1, 6, hour: 0)
                )
                let _ = epochAssert(tuple: ("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000008940"),
                                    generator: getMarsTuple(date:),
                                    date: setJulianDate(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                                    date2: setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
                )
                */
                
            case 5: // Dates
                // UNIX time
                Text("UNIX time")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(1969, 10, 19, hour: 0),
                                absoluteDate2: setGregorianDate(1970, 1, 1, hour: 0),
                                closestDate: setDate(1970, 1, 1, hour: 0),
                                absoluteTime: .seconds(-978307200)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now, absoluteTime: .seconds(-978307200)))
                
                // CFAbsoluteTime
                Text("Absolute time")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2000, 10, 19, hour: 0),
                                absoluteDate2: setGregorianDate(2001, 1, 1, hour: 0),
                                closestDate: setDate(2001, 1, 1, hour: 0),
                                absoluteTime: .zero))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now, absoluteTime: .zero))
                
                // 2038 bug (UNIX)
                Text("2³¹ seconds after Unix epoch")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2037, 11, 6, hour: 3, minute: 14, second: 8),
                                absoluteDate2: setGregorianDate(2038, 1, 19, hour: 3, minute: 14, second: 8),
                                closestDate: setDate(2038, 1, 19, hour: 3, minute: 14, second: 8),
                                absoluteTime: .seconds(1169176448)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(1169176448)))
                
                // 2106 bug (UNIX)
                Text("2³² seconds after Unix epoch")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2105, 11, 24, hour: 6, minute: 28, second: 16),
                                absoluteDate2: setGregorianDate(2106, 2, 7, hour: 6, minute: 28, second: 16),
                                closestDate: setDate(2106, 2, 7, hour: 6, minute: 28, second: 16),
                                absoluteTime: .seconds(3316660096)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(3316660096)))
                
            case 6: // Dates 2
                // Maximum APFS date
                // 2^32 - 1 seconds after HFS epoch
                Text("First date beyond HFS")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2039, 11, 24, hour: 6, minute: 28, second: 16),
                                absoluteDate2: setGregorianDate(2040, 2, 6, hour: 6, minute: 28, second: 16),
                                closestDate: setDate(2040, 2, 6, hour: 6, minute: 28, second: 16),
                                absoluteTime: .seconds(1233815296)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(1233815296)))
                
                // Timer bug count
                // 128 years * 365.2425 days/year * 86400 seconds/day after CFAbsoluteTime epoch
                Text("Timer bug")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2128, 10, 18, hour: 0, minute: 57, second: 36),
                                absoluteDate2: setGregorianDate(2129, 1, 1, hour: 0, minute: 57, second: 36),
                                closestDate: setDate(2129, 1, 1, hour: 0, minute: 57, second: 36),
                                absoluteTime: .seconds(4039289856)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(4039289856)))
                
                // Maximum settings date
                // 2^63 - 1 nanoseconds after CFAbsoluteTime epoch
                Text("First date beyond settings")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2293, 1, 27, hour: 23, minute: 47, second: 16, nanosecond: 854775808),
                                absoluteDate2: setGregorianDate(2293, 4, 11, hour: 23, minute: 47, second: 16, nanosecond: 854775808),
                                closestDate: setDate(2293, 4, 11, hour: 23, minute: 47, second: 16, nanosecond: 854775808),
                                absoluteTime: .seconds(9223372036) + .nanoseconds(854775808)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(9223372036) + .nanoseconds(854775808)))
                
                // Maximum APFS date
                // 2^64 - 1 nanoseconds after Unix epoch
                Text("First date beyond APFS")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(2554, 5, 4, hour: 23, minute: 34, second: 33, nanosecond: 709551616),
                                absoluteDate2: setGregorianDate(2554, 7, 21, hour: 23, minute: 34, second: 33, nanosecond: 709551616),
                                closestDate: setDate(2554, 7, 21, hour: 23, minute: 34, second: 33, nanosecond: 709551616),
                                absoluteTime: .seconds(17468436873) + .nanoseconds(709551616)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(17468436873) + .nanoseconds(709551616)))
            case 7: // Dates 3
                // Minimum calendar date (JD 0)
                Text("Minimum calendar date")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(-4713, 11, 1, hour: 12),
                                absoluteDate2: setGregorianDate(-4713, 11, 24, hour: 12),
                                closestDate: setDate(-4712, 1, 1, hour: 12),
                                absoluteTime: .seconds(-211845067200)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: getJulianDayNumberInterval(date: now))
                
                // NSDate.distantPast
                Text("Distant past")
                    .font(.headline)
                let _ = precondition(Date.distantPast == setDate(1, 1, 1, hour: 0))
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(0, 11, 1, hour: 0),
                                absoluteDate2: setGregorianDate(0, 12, 30, hour: 0),
                                closestDate: Date.distantPast))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: subtractDate(now, setJulianDate(0, 11, 1, hour: 0)))
                
                // NSDate.distantFuture
                Text("Distant future")
                    .font(.headline)
                let _ = precondition(Date.distantFuture == setDate(4001, 1, 1, hour: 0))
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(4000, 10, 4, hour: 0),
                                absoluteDate2: setGregorianDate(4001, 1, 1, hour: 0),
                                closestDate: Date.distantFuture))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: subtractDate(now, setJulianDate(4000, 10, 4, hour: 0)))
                
                // Maximum calendar date
                Text("Maximum calendar date")
                    .font(.headline)
                Text(epochLabel(reference: now,
                                absoluteDate: setJulianDate(506702, 7, 14, hour: 0),
                                absoluteDate2: setGregorianDate(506713, 2, 7, hour: 0),
                                closestDate: setDate(506713, 2, 7, hour: 0),
                                absoluteTime: .seconds(15927175497600)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                createIntervalClock(index: &index, date: now,
                                    interval: interval(date: now,
                                                       absoluteTime: .seconds(15927175497600)))
            
            case 8: // Calendars
                // Chinese calendar
                // Epoch reason: 2637 BC starts a 60-year cycle
                // presumed to have contained the Yellow Emperor's reign
                Text("Chinese calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(1983, 11, 20, hour: 0),
                                 generator: calendarGenerator(identifier: .chinese)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 First Month [1], 1 1 = 15 February, -2636\n" +
                     "01 First Month [1], 1 78 = 2 February, 1984")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.chinese)
                
                // Indian national calendar
                // Epoch reason: Rule of king Chashtana in 78 CE
                Text("Indian national calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(78, 1, 24, hour: 0),
                                 generator: calendarGenerator(identifier: .indian)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Chaitra [1], 0 Saka = 22 March, 78")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.indian)
                
                // Islamic calendar
                // Epoch reason: Hijrah (Muhammad's journey from Mecca to Medina)
                // according to Umar ibn Al-Khattab in 638 AD
                Text("Islamic calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(622, 5, 15, hour: 0),
                                 generator: calendarGenerator(identifier: .islamic)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Muharram [1], 1 AH = 18 July, 622")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.islamic)
                
                // Iranian Solar Hijri calendar
                // Epoch reason: Hijrah, but counts solar years instead of lunar years
                Text("Iranian Solar Hijri calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(622, 1, 18, hour: 0),
                                 generator: calendarGenerator(identifier: .persian)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Farvardin [1], 1 AP = 21 March, 622")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.persian)
                
            case 9: // Calendars 2
                // Julian calendar
                // Note: Inconsistent leap years in early adoption not accounted for
                // Epoch reason: Jesus' incarnation according to Dionysius in 525 AD
                Text("Julian calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(1, 1, 1, hour: 0),
                                 generator: getJulianTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Martius [1], 1 AD = 27 February, 1")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: "julian")
                
                // Ethiopic calendar
                // Annunciation of the Incarnation of Jesus on 25 March AD 9 (Julian),
                // as calculated by Annianus of Alexandria c. 400
                Text("Ethiopic calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(8, 6, 29, hour: 0),
                                 generator: calendarGenerator(identifier: .ethiopicAmeteMihret)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Meskerem [1], 1 Amete Mihret = 27 August, 8")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.ethiopicAmeteMihret)
                
                // Thai Buddhist calendar
                // Epoch reason: Death of Siddhartha Gautama
                // according to Thai Buddhist tradition is 11 March 544 BCE
                Text("Thai Buddhist calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(1582, 8, 5, hour: 0),
                                 generator: calendarGenerator(identifier: .buddhist)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("15 October [10], 2125 BE = 15 October, 1582")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.buddhist)
                
                
                // Baha'i calendar
                // Tabular adjustment provided for 2015 ..< 2065
                // NOTE: We assume the year starts on 20 March from then on
                // Epoch reason: 1844 AD is the year the Bab started his ministry
                Text("Baha'i calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(1844, 1, 9, hour: 0),
                                 generator: getBahaiTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Bahá [1], 1 BE = 21 March, 1844")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: "bahai")
            case 10: // Calendars 3
                // Mayan long count calendar
                // Epoch reason: Creation according to Maya
                Text("Mayan Long Count calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(-3113, 7, 6, hour: 0),
                                 generator: getMayanTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("00.00.00.00.00.00 = 11 August, 3114 BC")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: "mayan")
                
                // Hebrew calendar
                // Epoch reason: Creation of the world according to Maimonides in 1178 AD
                Text("Hebrew calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(-3760, 8, 7, hour: 0),
                                 generator: calendarGenerator(identifier: .hebrew)))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Tishri [1], 1 AM = 7 September, -3760")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: Calendar.Identifier.hebrew)
                
                // The next two calendars are the same,
                // except for month names and their epoch
                // Note: This is a rules-based approximation,
                // historical inconsistent intercalations not accounted for
                
                // Ancient Babylonian calendar
                // Epoch reason: Babylonian reckoning of Seleucid era,
                // from Seleucus I Nicator's reconquest of Babylon in 312-1 BC
                Text("Ancient Babylonian calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(-310, 1, 28, hour: 0),
                                 generator: getBabylonTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Nīsannu [1], 1 SE = 28 March, 311 BC")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: "babylon")
                
                // Ancient Sumerian calendar
                // Epoch reason: Reign of Babylonian king Nabû-nāṣir who reformed the calendar began in 747 BC
                Text("Ancient Sumerian calendar")
                    .font(.headline)
                Text(epochString(date: setJulianDate(-746, 2, 14, hour: 0),
                                 generator: getSumerianTuple))
                    .font(.system(size: 14)).multilineTextAlignment(.center)
                /*Text("01 Parazaŋar [1], 1 AN = 14 April, 747 BC")
                    .font(.system(size: 14)).multilineTextAlignment(.center)*/
                createClock(index: &index, delta: .zero, date: now,
                            identifier: "sumerian")
            case 11: // Timer Test
                Button(action: {
                    isWaiting = true
                    showDetails = true
                    let d1 = AbsoluteDate().timeIntervalSinceReferenceDate
                    let length: TimeInterval = 1.0
                    _ = Timer.scheduledTimer(withTimeInterval: length, repeats: false) { _ in
                        let d2 = AbsoluteDate().timeIntervalSinceReferenceDate
                        result = d2 - d1
                        pass = result > .milliseconds(900) && result < .milliseconds(1100)
                        isWaiting = false
                    }
                }) {
                    Label("Test", systemImage: "hourglass")
                        .padding()
                        .foregroundColor(Color.blue)
                        .font(.largeTitle)
                        .cornerRadius(10)
                }

                if showDetails {
                    Text("\n")
                    let str = isWaiting ? "Testing..." : (
                        "Expect: \(format(value: 1e6)) μs = 1 s\n" +
                        "Actual: \(format(value: (result * 1e6).timeComponents.seconds)) μs"
                    )
                    Text(str).font(.title)
                    if !isWaiting {
                        Text(pass ? "✅ Test passed" : "❌ Test failed")
                            .font(.title)
                            .foregroundColor(pass ? .green : .red)
                    }
                }
                
                Spacer(minLength: 30)
                
                // Errors in TimeInterval, for comparison purposes
                Text("UNIX error: \(format(value: 1e6 * now.closestDate.timeIntervalSince1970.ulp, digits: 3)) μs\n" +
                     "Absolute error: \(format(value: 1e6 * now.closestDate.timeIntervalSinceReferenceDate.ulp, digits: 3)) μs\n")
                
                Text("Beginning January 1, 2129 at 00:57:36, timers trigger immediately instead of respecting the duration.\nThis test creates a 1 second timer, allowing you to test if timers work as expected.")
            default:
                Text("Unimplemented")
            }
        }.onReceive(MainView.runLoopTimer) { time in
            now = AbsoluteDate()
        }
    }
}

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
            .frame(width: 500, height: 700)
    }
}
