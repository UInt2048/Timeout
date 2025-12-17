//
//  CFAbsoluteDate.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/16.
//

import Foundation

public typealias POSIXDuration = Duration
public typealias CFAbsoluteDuration = Duration

public protocol AbsoluteDateProtocol: Comparable, Equatable, CustomStringConvertible {
    var representation: Duration { get }
    var closestDate: Date { get }
    var timeComponents: DurationComponents { get }
    static var zero: Self { get }
    
    var posix: POSIXDuration { get }
    static func posixNonLeap(_ posix: POSIXDuration) -> Self
    
    static func unsafeNow() -> Self
    static func safeNow() -> Self
    
    func equals(rhs: Self) -> Bool
    func difference(rhs: Self) -> Duration
    func adding(duration: Duration) -> Self
    func subtracting(duration: Duration) -> Self
}

public extension AbsoluteDateProtocol {
    var description: String {
        getCalendarTuple(date: self, identifier: .iso8601).description
    }
}

infix operator +?: AdditionPrecedence
infix operator -?: AdditionPrecedence

public func ==<T: AbsoluteDateProtocol> (lhs: T, rhs: T) -> Bool {
    lhs.equals(rhs: rhs)
}

public func -<T: AbsoluteDateProtocol> (lhs: T, rhs: T) -> Duration {
    lhs.difference(rhs: rhs)
}

public func +<T: AbsoluteDateProtocol> (lhs: T, rhs: Duration) -> T {
    lhs.adding(duration: rhs)
}

public func -<T: AbsoluteDateProtocol> (lhs: T, rhs: Duration) -> T {
    lhs.subtracting(duration: rhs)
}

public func +?<T: AbsoluteDateProtocol> (lhs: T, rhs: Duration) -> Duration {
    (lhs + rhs).representation
}

public func -?<T: AbsoluteDateProtocol> (lhs: T, rhs: Duration) -> Duration {
    (lhs - rhs).representation
}

public struct CFAbsoluteDate: Sendable, Comparable, Equatable, CustomStringConvertible {
    public var representation: CFAbsoluteDuration
    public var isPositiveLeapSecond: Duration
    
    public init(absoluteCF representation: CFAbsoluteDuration, isPositiveLeapSecond: Duration) {
        precondition(isPositiveLeapSecond >= .zero)
        self.representation = representation
        self.isPositiveLeapSecond = isPositiveLeapSecond
    }
    
    public static var zero: CFAbsoluteDate {
        self.init(absoluteCF: .zero, isPositiveLeapSecond: .zero)
    }

    public static func < (lhs: CFAbsoluteDate, rhs: CFAbsoluteDate) -> Bool {
        // If they are not leap seconds, in the same leap second, or another leap second of equal length
        if lhs.isPositiveLeapSecond == rhs.isPositiveLeapSecond {
            return lhs.representation < rhs.representation
        }
        // If they are different leap seconds entirely, then the seconds are comparable
        guard lhs.isPositiveLeapSecond == .zero || rhs.isPositiveLeapSecond == .zero else {
            return lhs.representation < rhs.representation
        }
        // If one is a leap second, and the other is not
        let leapSecond = lhs.isPositiveLeapSecond == .zero ? rhs : lhs
        let nonLeapSecond = lhs.isPositiveLeapSecond == .zero ? lhs : rhs
        
        // If the non-leap second is smaller than the leap second, then the seconds are comparable
        guard leapSecond.representation >= nonLeapSecond.representation else {
            return lhs.representation < rhs.representation
        }
        
        // Since the non-leap second is bigger, we have to ensure it isn't a repetition
        // To do this, we can subtract the leap second's duration
        let leapRepresentation = leapSecond.representation - leapSecond.isPositiveLeapSecond
        
        // If the right hand side is the leap second
        if lhs.isPositiveLeapSecond == .zero {
            return nonLeapSecond.representation < leapRepresentation
        }
        
        // If the left hand side is the leap second
        return leapRepresentation < nonLeapSecond.representation
    }
    
    public func equals(rhs: CFAbsoluteDate) -> Bool {
        self.representation == rhs.representation && self.isPositiveLeapSecond == rhs.isPositiveLeapSecond
    }
    
    public var timeComponents: DurationComponents {
        representation.timeComponents
    }
}

public extension CFAbsoluteDate {
    init(posix: POSIXDuration, isPositiveLeapSecond: Duration) {
        self.init(absoluteCF: posix - .seconds(kCFAbsoluteTimeIntervalSince1970), isPositiveLeapSecond: isPositiveLeapSecond)
    }
    
    static func posixNonLeap(_ posix: POSIXDuration) -> CFAbsoluteDate {
        return CFAbsoluteDate(posix: posix, isPositiveLeapSecond: .zero)
    }
    
    var posix: POSIXDuration {
        representation + .seconds(kCFAbsoluteTimeIntervalSince1970)
    }
    
    // Be careful, this conversion loses information
    var closestDate: Date {
        let (seconds, attoseconds) = timeComponents
        return Date(timeIntervalSinceReferenceDate: Double(seconds) + 1e-18 * Double(attoseconds))
    }
    
    static func unsafeNow() -> CFAbsoluteDate {
        var ts: timespec = timespec()
        clock_gettime(CLOCK_REALTIME, &ts)
        return CFAbsoluteDate(posix: .seconds(ts.tv_sec) + .nanoseconds(ts.tv_nsec), isPositiveLeapSecond: .zero)
    }
}

// These operators do not respect leap seconds

infix operator +!: AdditionPrecedence
infix operator -!: AdditionPrecedence

infix operator +!?: AdditionPrecedence
infix operator -!?: AdditionPrecedence

infix operator ?!: AdditionPrecedence

infix operator /!?: MultiplicationPrecedence

public extension CFAbsoluteDate {
    static func -! (_ lhs: CFAbsoluteDate, _ rhs: CFAbsoluteDate) -> Duration {
        lhs.representation - rhs.representation
    }
    
    static func +! (_ lhs: CFAbsoluteDate, _ rhs: Duration) -> CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: lhs.representation + rhs, isPositiveLeapSecond: .zero)
    }
    
    static func -! (_ lhs: CFAbsoluteDate, _ rhs: Duration) -> CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: lhs.representation - rhs, isPositiveLeapSecond: .zero)
    }
    
    static func +!? (_ lhs: CFAbsoluteDate, _ rhs: Duration) -> Duration {
        (lhs +! rhs).representation
    }
    
    static func -!? (_ lhs: CFAbsoluteDate, _ rhs: Duration) -> Duration {
        (lhs -! rhs).representation
    }
    
    static func ?! (_ lhs: CFAbsoluteDate, _ rhs: Duration) -> CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: lhs.representation, isPositiveLeapSecond: rhs)
    }
    
    static func /!? (_ lhs: CFAbsoluteDate, _ rhs: Duration) -> (q: Int64, r: Duration) {
        precondition(rhs.timeComponents.attoseconds == 0)
        let duration = rhs.timeComponents.seconds
        
        let (seconds, attoseconds) = lhs.timeComponents
        let days = seconds / duration
        let time = mod(seconds, duration)

        return (days, Duration(secondsComponent: time, attosecondsComponent: attoseconds))
    }
}
