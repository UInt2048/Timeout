//
//  OffsetAbsoluteDate.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/18.
//

import Foundation

public struct OffsetAbsoluteDate {
    public var representation: BigDuration
    public var isPositiveLeapSecond: BigDuration
    public var offset: BigDuration
    
    public init(representation: BigDuration, isPositiveLeapSecond: BigDuration, offset: BigDuration) {
        self.representation = representation
        self.isPositiveLeapSecond = isPositiveLeapSecond
        self.offset = offset
    }
    
    public init(absoluteCF: CFAbsoluteDate, offset: BigDuration) {
        self.init(representation: absoluteCF.representation + offset, isPositiveLeapSecond: absoluteCF.isPositiveLeapSecond, offset: offset)
    }
    
    func asOffset(_ offset: BigDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(representation: self.representation + (offset - self.offset),
                           isPositiveLeapSecond: self.isPositiveLeapSecond,
                           offset: offset)
    }
}

extension CFAbsoluteDate {
    public init(absoluteOffset: OffsetAbsoluteDate) {
        self.init(absoluteCF: absoluteOffset.representation - absoluteOffset.offset, isPositiveLeapSecond: absoluteOffset.isPositiveLeapSecond)
    }
    
    func asOffset(_ offset: BigDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: self, offset: offset)
    }
}

extension TAIAbsoluteDate {
    public init(absoluteOffset: OffsetAbsoluteDate) {
        self.init(absoluteCF: CFAbsoluteDate(absoluteOffset: absoluteOffset))
    }
}

extension OffsetAbsoluteDate: AbsoluteDateProtocol, CFDateProtocol {
    public static var zero: OffsetAbsoluteDate {
        self.init(absoluteCF: .zero, offset: .zero)
    }
    
    public var timeComponents: DurationComponents {
        representation.timeComponents
    }
    
    public var closestDate: Date {
        CFAbsoluteDate(absoluteOffset: self).closestDate
    }
    
    public var posix: POSIXDuration {
        CFAbsoluteDate(absoluteOffset: self).posix
    }
    
    public static func posixNonLeap(_ posix: POSIXDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate.posixNonLeap(posix), offset: .zero)
    }
    
    public static func unsafeNow() -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate.unsafeNow(), offset: .zero)
    }
    
    public static func safeNow() -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate.safeNow(), offset: .zero)
    }
    
    public static func < (lhs: OffsetAbsoluteDate, rhs: OffsetAbsoluteDate) -> Bool {
        CFAbsoluteDate(absoluteOffset: lhs) < CFAbsoluteDate(absoluteOffset: rhs)
    }
    
    public func equals(rhs: OffsetAbsoluteDate) -> Bool {
        CFAbsoluteDate(absoluteOffset: self) == CFAbsoluteDate(absoluteOffset: rhs)
    }
    
    public func difference(rhs: OffsetAbsoluteDate) -> BigDuration {
        CFAbsoluteDate(absoluteOffset: self) - CFAbsoluteDate(absoluteOffset: rhs)
    }
    
    public func adding(duration rhs: BigDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate(absoluteOffset: self) + rhs, offset: self.offset)
    }
    
    public func subtracting(duration rhs: BigDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate(absoluteOffset: self) - rhs, offset: self.offset)
    }
    
    public func dividing(duration rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        TAIAbsoluteDate(absoluteOffset: self) /? rhs
    }
    
    public func differenceUnsafe(rhs: OffsetAbsoluteDate) -> BigDuration {
        CFAbsoluteDate(absoluteOffset: self) -! CFAbsoluteDate(absoluteOffset: rhs)
    }
    
    public func addingUnsafe(duration rhs: BigDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate(absoluteOffset: self) +! rhs, offset: self.offset)
    }
    
    public func subtractingUnsafe(duration rhs: BigDuration) -> OffsetAbsoluteDate {
        OffsetAbsoluteDate(absoluteCF: CFAbsoluteDate(absoluteOffset: self) -! rhs, offset: self.offset)
    }
    
    public func dividingUnsafe(duration rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        precondition(rhs.timeComponents.attoseconds == .zero)
        let duration = rhs.timeComponents.seconds
        
        let (seconds, attoseconds) = self.timeComponents
        let days = seconds / duration
        let time = mod(seconds, duration)

        return (days, BigDuration(seconds: time, attoseconds: attoseconds))
    }
}
