//
//  LeapSecond.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/15.
//

import Foundation
private import TZDB

public final class LeapSecond: Sendable, CustomStringConvertible {
    let absoluteCF: CFAbsoluteDate
    let duration: Duration
    
    public init(_ absoluteCF: CFAbsoluteDate, duration: Duration) {
        self.absoluteCF = absoluteCF
        self.duration = duration
    }
    
    private convenience init(_ leapSecond: UnwrappedLeapSecond) {
        self.init(leapSecond.absoluteCF, duration: leapSecond.duration)
    }

    public var absoluteTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: absoluteCF)
    }
    
    public static var tzVersion: String {
        getTZVersion()
    }
    
    public static var leapSeconds: [LeapSecond] {
        getUnwrappedLeapSeconds(getLeapSecond()).map { LeapSecond($0) }
    }
    
    public var description: String {
        "Leap second of \(duration) at \(absoluteCF)"
    }
}

private extension LeapSecond {
    private typealias WrappedLeapSecond = [NSNumber] // (NSNumber, NSNumber)
    private typealias UnwrappedLeapSecond = (absoluteCF: CFAbsoluteDate, duration: Duration)

    private static func getUnwrappedLeapSeconds(_ leapSeconds: [WrappedLeapSecond]) -> [UnwrappedLeapSecond] {
        leapSeconds.map { leapSecond in
            let (date, value): (Int64, Int64) = (leapSecond[0].int64Value, leapSecond[1].int64Value)
            let absoluteCF: CFAbsoluteDate = CFAbsoluteDate(posix: .seconds(date), isPositiveLeapSecond: .zero)
            let duration: Duration = .seconds(value)
            return (absoluteCF, duration)
        }
    }
}
