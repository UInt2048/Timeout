//
//  AbsoluteDate.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/30.
//

import Foundation
import BigNum

public typealias TAIAbsoluteDuration = BigDuration

public struct TAIAbsoluteDate: Sendable, CustomStringConvertible {
    public var representation: TAIAbsoluteDuration
    
    public init(absoluteTAI representation: TAIAbsoluteDuration) {
        self.representation = representation
    }
    
    public init(absoluteCF: CFAbsoluteDate) {
        self.init(absoluteTAI: absoluteCF.representation + DeltaT.global.getDTAI(date: absoluteCF))
    }
    
    public init(_ date: any AbsoluteDateProtocol) {
        switch date {
        case let date as TAIAbsoluteDate:
            self.init(absoluteTAI: date.representation)
        case let date as CFAbsoluteDate:
            self.init(absoluteCF: date)
        case let date as OffsetAbsoluteDate:
            self.init(absoluteOffset: date)
        default:
            // No such implementation exists
            preconditionFailure()
        }
    }
    
    public var closestDate: Date {
        CFAbsoluteDate(absoluteTAI: self).closestDate
    }
    
    public static func unsafeNow() -> TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: CFAbsoluteDate.unsafeNow())
    }
    
    public var timeComponents: DurationComponents {
        representation.timeComponents
    }
    
    // Be careful when doing this as you'll lose leap seconds
    public var posix: POSIXDuration {
        CFAbsoluteDate(absoluteTAI: self).posix
    }
    
    public static func posixNonLeap(_ posix: POSIXDuration) -> TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: CFAbsoluteDate.posixNonLeap(posix))
    }
}

extension TAIAbsoluteDate: Comparable, Equatable, AbsoluteDateProtocol {

    public static var zero: TAIAbsoluteDate {
        self.init(absoluteTAI: .zero)
    }

    public static func < (lhs: TAIAbsoluteDate, rhs: TAIAbsoluteDate) -> Bool {
        lhs.representation < rhs.representation
    }

    public func equals(rhs: TAIAbsoluteDate) -> Bool {
        self.representation == rhs.representation
    }
    
    public func difference(rhs: TAIAbsoluteDate) -> BigDuration {
        self.representation - rhs.representation
    }
    
    public func adding(duration rhs: BigDuration) -> TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteTAI: self.representation + rhs)
    }
    
    public func subtracting(duration rhs: BigDuration) -> TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteTAI: self.representation - rhs)
    }
    
    public func dividing(duration rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        precondition(rhs.timeComponents.attoseconds == .zero)
        let duration = rhs.timeComponents.seconds
        
        let (seconds, attoseconds) = self.timeComponents
        let days = seconds / duration
        let time = mod(seconds, duration)

        return (days, BigDuration(seconds: time, attoseconds: attoseconds))
    }
    
    public func differenceUnsafe(rhs: TAIAbsoluteDate) -> BigDuration {
        CFAbsoluteDate(absoluteTAI: self) -! CFAbsoluteDate(absoluteTAI: rhs)
    }
    
    public func addingUnsafe(duration rhs: BigDuration) -> TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: CFAbsoluteDate(absoluteTAI: self) +! rhs)
    }
    
    public func subtractingUnsafe(duration rhs: BigDuration) -> TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: CFAbsoluteDate(absoluteTAI: self) -! rhs)
    }
    
    public func dividingUnsafe(duration rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        CFAbsoluteDate(absoluteTAI: self) /!? rhs
    }
}

public extension TAIAbsoluteDate {
    static func safeNow() -> TAIAbsoluteDate {
        unsafeNow()
    }
}

/*
public struct AbsoluteDate {
    public var absoluteTime: AbsoluteTime
    public var leapSecondSmearing: BigDuration
    
    public init(absoluteTime: AbsoluteTime, smear: BigDuration) {
        self.absoluteTime = absoluteTime
        self.leapSecondSmearing = smear
    }
    
    public init(absoluteTime: AbsoluteTime) {
        self.init(absoluteTime: absoluteTime, smear: .zero)
    }
    
    public init(secondsSinceReferenceDate seconds: Int64, nanoseconds: Int64) {
        self.init(absoluteTime: BigDuration(secondsComponent: seconds, attosecondsComponent: 1_000_000_000 * nanoseconds))
    }
    
    public var closestDate: Date {
        let (seconds, attoseconds) = absoluteTime.components
        return Date(timeIntervalSinceReferenceDate: Double(seconds) + 1e-18 * Double(attoseconds))
    }
}

extension AbsoluteDate: Comparable {
    public static func < (lhs: AbsoluteDate, rhs: AbsoluteDate) -> Bool {
        lhs.absoluteTime < rhs.absoluteTime
    }
}

extension AbsoluteDate: Equatable {
    public static func == (lhs: AbsoluteDate, rhs: AbsoluteDate) -> Bool {
        lhs.absoluteTime == rhs.absoluteTime
    }
}

extension AbsoluteDate {
    public static func + (_ lhs: AbsoluteDate, _ rhs: BigDuration) -> AbsoluteDate {
      return AbsoluteDate(absoluteTime: lhs.absoluteTime + rhs)
    }

    public static func - (_ lhs: AbsoluteDate, _ rhs: BigDuration) -> AbsoluteDate {
      return AbsoluteDate(absoluteTime: lhs.absoluteTime - rhs)
    }
}

extension AbsoluteDate {
    public var referenceSeconds: Int64 {
        absoluteTime.timeComponents.seconds
    }
    
    public static var distantPast: AbsoluteDate {
        AbsoluteDate(absoluteTime: AbsoluteTime(secondsComponent: Int64.min, attosecondsComponent: 0))
    }
    
    public static var distantFuture: AbsoluteDate {
        AbsoluteDate(absoluteTime: AbsoluteTime(secondsComponent: Int64.max, attosecondsComponent: Int64(999_999_999_999_999_999)))
    }
}

extension AbsoluteDate: CustomStringConvertible {
    public var description: String {
        let tuple = getCalendarTuple(date: AbsoluteDate.nearLeapSecond().absoluteDate, identifier: .gregorian)
        let str = "\(tuple.weekday), \(tuple.day) \(tuple.month) @ \(roundedTimeFormatter(string: tuple.time, digits: 0))"
        let attoseconds = self.absoluteTime.timeComponents.attoseconds
        let result = attoseconds == 0 ? str : "\(str), \(format(value: attoseconds)) attoseconds"
        return "\(result), smear = \(leapSecondSmearing)"
    }
}

extension AbsoluteDate {
    fileprivate static func absoluteMidnight(time: AbsoluteTime) -> AbsoluteDate {
        let seconds = time.timeComponents.seconds / 86400 * 86400
        return AbsoluteDate(secondsSinceReferenceDate: seconds, nanoseconds: 0)
    }
    
    public static func getUnsafeDate() -> AbsoluteDate {
        var ts: timespec = timespec()
        clock_gettime(CLOCK_REALTIME, &ts)
        let (seconds, nanoseconds) = (Int64(ts.tv_sec) - Int64(kCFAbsoluteTimeIntervalSince1970), Int64(ts.tv_nsec))
        let unsmeared = AbsoluteTime(secondsComponent: seconds, nanoseconds: nanoseconds)
        return AbsoluteDate(absoluteTime: unsmeared)
    }
    
    public static func nearLeapSecond() -> LeapSecond {
        let buffer = BigDuration.seconds(43200)
        let leap = DeltaT.global.leapSeconds.first { $0.absoluteDate > getUnsafeDate() - buffer }
        return leap ?? LeapSecond(AbsoluteDate.distantFuture, duration: .seconds(0))
    }
    
    public func shouldWarnLeapSecond() -> Bool {
        let proximity = AbsoluteDate.nearLeapSecond().absoluteTime - self.absoluteTime
        return proximity > .seconds(-43200) && proximity < .seconds(43200)
    }
    
    public func isCurrentlyPositiveLeapSecond() -> Bool {
        precondition(!(self.leapSecondSmearing == .zero && shouldWarnLeapSecond()))
        return self.referenceSeconds >= AbsoluteDate.nearLeapSecond().absoluteDate.referenceSeconds && self.leapSecondSmearing < .zero
    }
    
    public static func correctDate(unsafe: AbsoluteDate) -> (corrected: AbsoluteTime, delta: BigDuration) {
        correctDate(unsafe: unsafe.absoluteTime)
    }
    
    public static func correctDate(unsafe: AbsoluteTime) -> (corrected: AbsoluteTime, delta: BigDuration) {
        var absoluteTime = unsafe
        var smearDelta = BigDuration.zero
        
        let isLeapSecondUnreliable = true
        if isLeapSecondUnreliable {
            let posixDay = BigDuration.seconds(86400)
            let posixHalfDay = BigDuration.seconds(43200)
            
            let leapSecond = AbsoluteDate.nearLeapSecond()
            let smearInterval = (start: leapSecond.absoluteDate - posixHalfDay,
                                 end: leapSecond.absoluteDate + posixHalfDay)
            let posixLength = smearInterval.end.absoluteTime - smearInterval.start.absoluteTime
            let trueLength = posixLength + leapSecond.duration
            
            precondition(posixLength == posixDay)
            precondition(trueLength.timeComponents.attoseconds == 0)
            
            let posixSeconds = Double(posixLength.timeComponents.seconds)
            let trueSeconds = Double(trueLength.timeComponents.seconds)
            
            if unsafe.timeComponents.seconds >= smearInterval.start.referenceSeconds &&
                unsafe.timeComponents.seconds <= smearInterval.end.referenceSeconds {
                let smearDuration = unsafe - smearInterval.start.absoluteTime
                //print("(1) Time since start of smear: \(smearDuration)")
                var smearedTime = closeMult(smearDuration, trueSeconds / posixSeconds)
                //print("(2) Smeared time since start of smear: \(smearedTime)")
                
                if smearedTime >= posixHalfDay + leapSecond.duration {
                    smearedTime -= leapSecond.duration
                }
                //print("(3) Leap second corrected smear time: \(smearedTime)")
                
                absoluteTime = smearInterval.start.absoluteTime + smearedTime
                smearDelta = smearDuration - smearedTime
            }
        }
        
        return (absoluteTime, smearDelta)
    }
    
    public init() {
        let (absoluteTime, smearDelta) = AbsoluteDate.correctDate(unsafe: AbsoluteDate.getUnsafeDate())
        self.init(absoluteTime: absoluteTime, smear: smearDelta)
    }
}
*/
