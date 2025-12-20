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
        return self.representation /? rhs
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
