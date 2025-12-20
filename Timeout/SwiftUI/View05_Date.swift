//
//  DateView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var view05: some View {
        // UNIX time
        CFClock(title: "UNIX time",
                julianCF(1969, 10, 19, .zero),
                gregorianCF(1970, 1, 1, .zero),
                setDate(1970, 1, 1, hour: 0),
                durationCF: .seconds(-978307200),
                absoluteCF: nowCF)
        
        // CFAbsoluteTime
        CFClock(title: "Absolute time",
                julianCF(2000, 10, 19, .zero),
                gregorianCF(2001, 1, 1, .zero),
                setDate(2001, 1, 1, hour: 0),
                durationCF: .zero,
                absoluteCF: nowCF)
        
        // 2038 bug (UNIX)
        CFClock(title: "2³¹ seconds after Unix epoch",
                julianCF(2037, 11, 6, hour: 3, minute: 14, second: 8),
                gregorianCF(2038, 1, 19, hour: 3, minute: 14, second: 8),
                setDate(2038, 1, 19, hour: 3, minute: 14, second: 8),
                durationCF: .seconds(1169176448),
                absoluteCF: nowCF)
        
        // 2106 bug (UNIX)
        CFClock(title: "2³² seconds after Unix epoch",
                julianCF(2105, 11, 24, hour: 6, minute: 28, second: 16),
                gregorianCF(2106, 2, 7, hour: 6, minute: 28, second: 16),
                setDate(2106, 2, 7, hour: 6, minute: 28, second: 16),
                durationCF: .seconds(3316660096),
                absoluteCF: nowCF)
    }
}

extension MainView {
    @ViewBuilder
    var view06: some View {
        // Maximum HFS date
        // 2^32 - 1 seconds after HFS epoch
        CFClock(title: "First date beyond HFS",
                julianCF(2039, 11, 24, hour: 6, minute: 28, second: 16),
                gregorianCF(2040, 2, 6, hour: 6, minute: 28, second: 16),
                setDate(2040, 2, 6, hour: 6, minute: 28, second: 16),
                durationCF: .seconds(1233815296),
                absoluteCF: nowCF)
        
        // Timer bug count
        // 128 years * 365.2425 days/year * 86400 seconds/day after CFAbsoluteTime epoch
        CFClock(title: "Timer bug",
                julianCF(2128, 10, 18, hour: 0, minute: 57, second: 36),
                gregorianCF(2129, 1, 1, hour: 0, minute: 57, second: 36),
                setDate(2129, 1, 1, hour: 0, minute: 57, second: 36),
                durationCF: .seconds(4039289856),
                absoluteCF: nowCF)
        
        // Maximum settings date
        // 2^63 - 1 nanoseconds after CFAbsoluteTime epoch
        CFClock(title: "First date beyond settings",
                julianCF(2293, 1, 27, hour: 23, minute: 47, second: 16, fraction: .nanoseconds(854775808)),
                gregorianCF(2293, 4, 11, hour: 23, minute: 47, second: 16, fraction: .nanoseconds(854775808)),
                setDate(2293, 4, 11, hour: 23, minute: 47, second: 16, nanosecond: 854775808),
                durationCF: .seconds(9223372036) + .nanoseconds(854775808),
                absoluteCF: nowCF)
        
        // Maximum APFS date
        // 2^64 - 1 nanoseconds after Unix epoch
        CFClock(title: "First date beyond APFS",
                julianCF(2554, 5, 4, hour: 23, minute: 34, second: 33, fraction: .nanoseconds(709551616)),
                gregorianCF(2554, 7, 21, hour: 23, minute: 34, second: 33, fraction: .nanoseconds(709551616)),
                setDate(2554, 7, 21, hour: 23, minute: 34, second: 33, nanosecond: 709551616),
                durationCF: .seconds(17468436873) + .nanoseconds(709551616),
                absoluteCF: nowCF)
    }
}

extension MainView {
    @ViewBuilder
    var view07: some View {
        // Minimum calendar date (JD 0)
        CFClock(title: "Minimum calendar date",
                julianCF(-4713, 11, 1, .zero, hour: 12),
                gregorianCF(-4713, 11, 24, .zero, hour: 12),
                setDate(-4712, 1, 1, hour: 12),
                durationCF: .seconds(-211845067200),
                absoluteCF: nowCF)
        
        // NSDate.distantPast
        let _ = precondition(Date.distantPast == setDate(1, 1, 1, hour: 0))
        CFClock(title: "Distant past",
                julianCF(0, 11, 1, .zero, hour: 0),
                gregorianCF(0, 12, 30, .zero, hour: 0),
                Date.distantPast,
                durationCF: .seconds(-63114076800),
                absoluteCF: nowCF)
        
        // NSDate.distantFuture
        let _ = precondition(Date.distantFuture == setDate(4001, 1, 1, hour: 0))
        CFClock(title: "Distant future",
                julianCF(4000, 10, 4, .zero, hour: 0),
                gregorianCF(4001, 1, 1, .zero, hour: 0),
                Date.distantFuture,
                durationCF: .seconds(63113904000),
                absoluteCF: nowCF)
        
        // Maximum calendar date
        CFClock(title: "Maximum calendar date",
                julianCF(506702, 7, 14, .zero, hour: 0),
                gregorianCF(506713, 2, 7, .zero, hour: 0),
                setDate(506713, 2, 7, hour: 0),
                durationCF: .seconds(15927175497600),
                absoluteCF: nowCF)
    }
}
