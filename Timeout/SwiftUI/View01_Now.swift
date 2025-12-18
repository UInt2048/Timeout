//
//  NowView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var view01: some View {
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
    }
}

extension MainView {
    @ViewBuilder
    var view02: some View {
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
    }
}
