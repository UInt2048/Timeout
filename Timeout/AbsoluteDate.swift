//
//  AbsoluteDate.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/30.
//

import Foundation

typealias AbsoluteTime = Duration

struct AbsoluteDate {
    public var timeIntervalSinceReferenceDate: AbsoluteTime
    
    public init(timeIntervalSinceReferenceDate: AbsoluteTime) {
        self.timeIntervalSinceReferenceDate = timeIntervalSinceReferenceDate
    }
    
    public init(secondsSinceReferenceDate seconds: Int64, nanoseconds: Int64) {
        self.timeIntervalSinceReferenceDate = Duration(secondsComponent: seconds, attosecondsComponent: 1_000_000_000 * nanoseconds)
    }
    
    public init() {
        var ts: timespec = timespec()
        clock_gettime(CLOCK_REALTIME, &ts)
        let seconds = Int64(ts.tv_sec) - 978307200
        let nanoseconds = Int64(ts.tv_nsec)
        self.init(secondsSinceReferenceDate: seconds, nanoseconds: nanoseconds)
    }
    
    public var closestDate: Date {
        let (seconds, attoseconds) = timeIntervalSinceReferenceDate.components
        return Date(timeIntervalSinceReferenceDate: Double(seconds) + 1e-18 * Double(attoseconds))
    }
}

extension AbsoluteDate: Comparable {
    static func < (lhs: AbsoluteDate, rhs: AbsoluteDate) -> Bool {
        lhs.timeIntervalSinceReferenceDate < rhs.timeIntervalSinceReferenceDate
    }
}

extension AbsoluteDate: Equatable {
    static func == (lhs: AbsoluteDate, rhs: AbsoluteDate) -> Bool {
        lhs.timeIntervalSinceReferenceDate == rhs.timeIntervalSinceReferenceDate
    }
}

extension AbsoluteDate {
    public static func + (_ lhs: AbsoluteDate, _ rhs: Duration) -> AbsoluteDate {
      return AbsoluteDate(timeIntervalSinceReferenceDate: lhs.timeIntervalSinceReferenceDate + rhs)
    }

    public static func - (_ lhs: AbsoluteDate, _ rhs: Duration) -> AbsoluteDate {
      return AbsoluteDate(timeIntervalSinceReferenceDate: lhs.timeIntervalSinceReferenceDate - rhs)
    }
}

import UInt128

extension Duration {
    init(machTicks: UInt64) {
        var s_timebase_info = mach_timebase_info_data_t()
        mach_timebase_info(&s_timebase_info)
        let attoseconds: Int128 = Int128(1_000_000_000) * Int128(machTicks) * Int128(s_timebase_info.numer) / Int128(s_timebase_info.denom)
        self.init(attoseconds: attoseconds)
    }
    
    /// The composite components of the `Duration`.
    ///
    /// This is intended for facilitating conversions to existing time types. The
    /// attoseconds value will not exceed 1e18 or be lower than 0.

    public var timeComponents: (seconds: Int64, attoseconds: Int64) {
        var (seconds, attoseconds) = self.components
        
        if attoseconds < 0 {
            seconds -= 1
            attoseconds += 1_000_000_000_000_000_000
        }
        
        return (seconds, attoseconds)
    }

}
