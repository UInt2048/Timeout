//
//  AbsoluteDate.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/30.
//

import Foundation

public typealias AbsoluteTime = Duration

public struct AbsoluteDate {
    public var absoluteTime: AbsoluteTime
    public var leapSecondSmearing: Duration
    
    public init(absoluteTime: AbsoluteTime, smear: Duration) {
        self.absoluteTime = absoluteTime
        self.leapSecondSmearing = smear
    }
    
    public init(absoluteTime: AbsoluteTime) {
        self.init(absoluteTime: absoluteTime, smear: .zero)
    }
    
    public init(secondsSinceReferenceDate seconds: Int64, nanoseconds: Int64) {
        self.init(absoluteTime: Duration(secondsComponent: seconds, attosecondsComponent: 1_000_000_000 * nanoseconds))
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
    public static func + (_ lhs: AbsoluteDate, _ rhs: Duration) -> AbsoluteDate {
      return AbsoluteDate(absoluteTime: lhs.absoluteTime + rhs)
    }

    public static func - (_ lhs: AbsoluteDate, _ rhs: Duration) -> AbsoluteDate {
      return AbsoluteDate(absoluteTime: lhs.absoluteTime - rhs)
    }
}

public extension AbsoluteDate {
    var timeComponents: DurationComponents {
        absoluteTime.timeComponents
    }
    
    var referenceSeconds: Int64 {
        timeComponents.seconds
    }
    
    static var distantPast: AbsoluteDate {
        AbsoluteDate(absoluteTime: AbsoluteTime(secondsComponent: Int64.min, attosecondsComponent: 0))
    }
    
    static var distantFuture: AbsoluteDate {
        AbsoluteDate(absoluteTime: AbsoluteTime(secondsComponent: Int64.max, attosecondsComponent: Int64(999_999_999_999_999_999)))
    }
}

extension AbsoluteDate: CustomStringConvertible {
    public var description: String {
        let tuple = getCalendarTuple(date: self, identifier: .gregorian)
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
    
    public static func nearLeapSecond() -> LeapSecond? {
        let buffer = Duration.seconds(43200)
        return DeltaT.global.leapSeconds.first { $0.absoluteDate > getUnsafeDate() - buffer }
    }
    
    public func shouldWarnLeapSecond() -> Bool {
        guard let leapSecond = AbsoluteDate.nearLeapSecond() else { return false }
        let proximity = leapSecond.absoluteTime - self.absoluteTime
        return proximity > .seconds(-43200) && proximity < .seconds(43200)
    }
    
    public func isCurrentlyPositiveLeapSecond() -> Bool {
        precondition(!(self.leapSecondSmearing == .zero && shouldWarnLeapSecond()))
        return self.referenceSeconds >= AbsoluteDate.nearLeapSecond()!.absoluteDate.referenceSeconds && self.leapSecondSmearing < .zero
    }
    
    public static func correctDate(unsafe: AbsoluteDate) -> (corrected: AbsoluteTime, delta: Duration) {
        correctDate(unsafe: unsafe.absoluteTime)
    }
    
    public static func correctDate(unsafe: AbsoluteTime) -> (corrected: AbsoluteTime, delta: Duration) {
        var absoluteTime = unsafe
        var smearDelta = Duration.zero
        
        let isLeapSecondUnreliable = true
        if isLeapSecondUnreliable {
            let posixDay = Duration.seconds(86400)
            let posixHalfDay = Duration.seconds(43200)
            
            guard let leapSecond = AbsoluteDate.nearLeapSecond() else {
                return (absoluteTime, smearDelta)
            }
            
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
