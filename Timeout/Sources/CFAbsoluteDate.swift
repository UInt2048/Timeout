//
//  CFAbsoluteDate.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/16.
//

import Foundation
import BigNum
import Algorithms

public typealias CFAbsoluteDuration = BigDuration

public protocol CFDateProtocol: AbsoluteDateProtocol {
    var isPositiveLeapSecond: BigDuration { get }
}

public struct CFAbsoluteDate: Sendable, Comparable, Equatable, CustomStringConvertible {
    public var representation: CFAbsoluteDuration
    public var isPositiveLeapSecond: BigDuration
    
    public init(absoluteCF representation: CFAbsoluteDuration, isPositiveLeapSecond: BigDuration) {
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
    static let kCFAbsoluteTimeIntervalSince1970: BigDuration = .seconds(978_307_200)
    
    init(posix: POSIXDuration, isPositiveLeapSecond: BigDuration) {
        self.init(absoluteCF: posix - CFAbsoluteDate.kCFAbsoluteTimeIntervalSince1970, isPositiveLeapSecond: isPositiveLeapSecond)
    }
    
    static func posixNonLeap(_ posix: POSIXDuration) -> CFAbsoluteDate {
        return CFAbsoluteDate(posix: posix, isPositiveLeapSecond: .zero)
    }
    
    var posix: POSIXDuration {
        representation + CFAbsoluteDate.kCFAbsoluteTimeIntervalSince1970
    }
    
    // Be careful, this conversion loses information
    var closestDate: Date {
        return Date(timeIntervalSinceReferenceDate: representation.closestTimeInterval)
    }
    
    static func unsafeNow() -> CFAbsoluteDate {
        var ts: timespec = timespec()
        clock_gettime(CLOCK_REALTIME, &ts)
        return CFAbsoluteDate(posix: .seconds(ts.tv_sec) + .nanoseconds(ts.tv_nsec), isPositiveLeapSecond: .zero)
    }
}

// These operators do not respect leap seconds

public extension CFAbsoluteDate {
    func differenceUnsafe(rhs: CFAbsoluteDate) -> BigDuration {
        self.representation - rhs.representation
    }
    
    func addingUnsafe(duration rhs: BigDuration) -> CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: self.representation + rhs, isPositiveLeapSecond: .zero)
    }
    
    func subtractingUnsafe(duration rhs: BigDuration) -> CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: self.representation - rhs, isPositiveLeapSecond: .zero)
    }
    
    func dividingUnsafe(duration rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        precondition(rhs.timeComponents.remainder == .zero)
        let duration = rhs.timeComponents.seconds
        
        let (seconds, remainder) = self.timeComponents
        let days = seconds / duration
        let time = mod(seconds, duration)

        return (days, BigDuration(seconds: time, remainder: remainder))
    }
}

infix operator ?!: AdditionPrecedence

public extension CFAbsoluteDate {
    static func ?! (_ lhs: CFAbsoluteDate, _ rhs: BigDuration) -> CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: lhs.representation, isPositiveLeapSecond: rhs)
    }
}

public extension CFAbsoluteDate {
    static var distantPast: CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: CFAbsoluteDuration(seconds: Int64.min, attoseconds: 0),
                       isPositiveLeapSecond: .zero)
    }
    
    static var distantFuture: CFAbsoluteDate {
        CFAbsoluteDate(absoluteCF: CFAbsoluteDuration(seconds: Int64.max, attoseconds: Int64(999_999_999_999_999_999)),
                       isPositiveLeapSecond: .zero)
    }
}

public extension CFAbsoluteDate {
    var nearLeapSecond: FastLeapSecond? {
        let buffer = self - .seconds(43200)
        let index = DeltaT.global.leapSeconds.partitioningIndex { $0.absoluteCF > buffer }
        return DeltaT.global.leapSeconds[safe: index]
    }
    
    var shouldWarnLeapSecond: Bool {
        guard let leapSecond = nearLeapSecond else {
            return false
        }
        
        let proximity = leapSecond.absoluteCF - self
        return proximity > .seconds(-43200) && proximity < .seconds(43200)
    }
    
    static func safeNow() -> CFAbsoluteDate {
        unsafeNow()
    }
}

// Time to account for leap seconds now...

extension CFAbsoluteDate: AbsoluteDateProtocol, CFDateProtocol {
    init(absoluteTAI: TAIAbsoluteDate) {
        let unsafeCF = absoluteTAI.representation - DeltaT.global.getDTAI(date: absoluteTAI)
        
        // If this is a leap second, this will get the date in the future after the leap second is over
        let unsafe = CFAbsoluteDate(absoluteCF: unsafeCF, isPositiveLeapSecond: .zero)
        let roundtrip = TAIAbsoluteDate(absoluteCF: unsafe)
        
        // Now we can get the length of the leap second, if there is one, by subtraction
        let duration = roundtrip.representation - absoluteTAI.representation
        
        self.init(absoluteCF: unsafeCF, isPositiveLeapSecond: duration)
    }
    
    public func difference(rhs: CFAbsoluteDate) -> BigDuration {
        guard self != rhs else {
            return .zero
        }
        
        return TAIAbsoluteDate(absoluteCF: self) - TAIAbsoluteDate(absoluteCF: rhs)
    }
    
    public func adding(duration rhs: BigDuration) -> CFAbsoluteDate {
        guard rhs != .zero else {
            return self
        }
        
        return CFAbsoluteDate(absoluteTAI: TAIAbsoluteDate(absoluteCF: self) + rhs)
    }
    
    public func subtracting(duration rhs: BigDuration) -> CFAbsoluteDate {
        guard rhs != .zero else {
            return self
        }
        
        return CFAbsoluteDate(absoluteTAI: TAIAbsoluteDate(absoluteCF: self) - rhs)
    }
    
    public func dividing(duration rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        return TAIAbsoluteDate(absoluteCF: self) /? rhs
    }
}
