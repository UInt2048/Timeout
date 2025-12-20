//
//  SpaceView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI
import BigNum

extension MainView {
    @ViewBuilder
    var view04: some View {
        // Lunar time (TL) has an average drift of 56 μs/day.
        // From an Earth perspective, TL should be compatible with TT after appropriate relativistic correction.
        // Source: https://arxiv.org/abs/2406.16147
        
        // Similarly, Mars time has an average drift of 477 μs/day.
        // As before, for us on Earth, we do not need to provide these relativistic corrections.
        // Source: https://iopscience.iop.org/article/10.3847/1538-3881/ae0c16
        
        let dTT: BigDuration = .milliseconds(32184)
        
        // Mars sol date
        // A sol is 24 hours, 39 minutes, and 35.24409 seconds
        // Therefore, this clock proceeds at only 97.32443% speed
        TAIClock(title: "Mars sol date (Mars clock)",
                 subtitle: "Clock speed is 97.32443% so 1 sol = 24 h\n" +
                 epochString(date: julianCF(1999, 10, 24,
                                            hour: 0, minute: 1, second: 25,
                                            fraction: .attoseconds(455_050_015_786_688_000)),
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
                                            fraction: .attoseconds(455_050_015_786_688_000)),
                             generator: getMarsTuple),
                 delta: dTT,
                 absoluteTAI: nowTAI,
                 identifier: "mars")
    }
}
