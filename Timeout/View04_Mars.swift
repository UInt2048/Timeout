//
//  MarsView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var view04: some View {
        // TODO: Do we need correction for ΔT in tuples as well?
        
        // Clock 1
        let _ = epochAssert(tuple: CalendarTuple("Sol Solis", "-1", "Airy Mean Time", "23:55:58.001430648"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1873, 10, 17, .zero, hour: 12),
                            gregorianCF(1873, 12, 29, .zero, hour: 12),
                            setDate(1873, 12, 29, hour: 12)
        )
        let _ = epochAssert(tuple: CalendarTuple("Sol Mercurii", "44,795", "Airy Mean Time", "23:58:36.831360000"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1999, 10, 24, .zero, hour: 0),
                            gregorianCF(2000, 1, 6, .zero, hour: 0),
                            setDate(2000, 1, 6, hour: 0)
        )
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000000000"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455050016),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050016),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050016)
        )
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000008271"),
                            generator: getMarsSecondsTuple(date:),
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
        )
        
        // Clock 2
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Solis", "-1", "Airy Mean Time", "24:35:26.592733344"),
                            generator: getMarsTuple,
                            julianCF(1873, 10, 17, .zero, hour: 12),
                            gregorianCF(1873, 12, 29, .zero, hour: 12),
                            setDate(1873, 12, 29, hour: 12)
        )
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Mercurii", "44,795", "Airy Mean Time", "24:38:09.789096454"),
                            generator: getMarsTuple,
                            julianCF(1999, 10, 24, .zero, hour: 0),
                            gregorianCF(2000, 1, 6, .zero, hour: 0),
                            setDate(2000, 1, 6, hour: 0)
        )
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000000000"),
                            generator: getMarsTuple,
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455050430),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050430),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455050430)
        )
        
        let _ = epochAssert(tuple: CalendarTuple("Sol Jovis", "44,796", "Airy Mean Time", "00:00:00.000008085"),
                            generator: getMarsTuple,
                            julianCF(1999, 10, 24, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                            gregorianCF(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515),
                            setDate(2000, 1, 6, hour: 0, minute: 1, second: 25, nanosecond: 455058515)
        )
        
        let dTT: Duration = .milliseconds(32184)
        
        // Mars sol date
        // A sol is 24 hours, 39 minutes, and 35.24409 seconds
        // Therefore, this clock proceeds at only 97.32443% speed
        TAIClock(title: "Mars sol date (Mars clock)",
                 subtitle: "Clock speed is 97.32443% so 1 sol = 24 h\n" +
                 epochString(date: julianCF(1999, 10, 24,
                                            hour: 0, minute: 1, second: 25,
                                            nanosecond: 455050016),
                             generator: getMarsSecondsTuple),
                    delta: dTT,
                    absoluteTAI: nowTAI,
                    rate: 1 / solDayRatio,
                    identifier: "marsseconds")
        
        // Mars sol date
        // The analog clock has 13 hour positions:
        // 0-12 = hours 0-12, then 1-12 = hours 13-24
        TAIClock(title: "Mars sol date (Earth clock)",
                 subtitle: "1 sol = 24 h, 39 min, and 35.24409 sec\n" +
                 epochString(date: julianCF(1999, 10, 24,
                                            hour: 0, minute: 1, second: 25,
                                            nanosecond: 455050430),
                             generator: getMarsTuple),
                 delta: dTT,
                 absoluteTAI: nowTAI,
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
    }
}
