//
//  AbsoluteDateProtocol.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/18.
//

import Foundation
import BigNum

public typealias POSIXDuration = BigDuration

public protocol AbsoluteDateProtocol: Comparable, Equatable, CustomStringConvertible {
    var representation: BigDuration { get }
    var closestDate: Date { get }
    var timeComponents: DurationComponents { get }
    static var zero: Self { get }
    
    var posix: POSIXDuration { get }
    static func posixNonLeap(_ posix: POSIXDuration) -> Self
    
    static func unsafeNow() -> Self
    static func safeNow() -> Self
    
    func equals(rhs: Self) -> Bool
    
    func difference(rhs: Self) -> BigDuration
    func adding(duration: BigDuration) -> Self
    func subtracting(duration: BigDuration) -> Self
    func dividing(duration: BigDuration) -> (q: DurationInteger, r: BigDuration)
    
    func differenceUnsafe(rhs: Self) -> BigDuration
    func addingUnsafe(duration: BigDuration) -> Self
    func subtractingUnsafe(duration: BigDuration) -> Self
    func dividingUnsafe(duration: BigDuration) -> (q: DurationInteger, r: BigDuration)
}

public extension AbsoluteDateProtocol {
    var description: String {
        getCalendarTuple(date: self, identifier: .iso8601).description
    }
}

infix operator +!: AdditionPrecedence
infix operator -!: AdditionPrecedence

infix operator +?: AdditionPrecedence
infix operator -?: AdditionPrecedence
infix operator /?: MultiplicationPrecedence

infix operator +!?: AdditionPrecedence
infix operator -!?: AdditionPrecedence
infix operator /!?: MultiplicationPrecedence

public func ==<T: AbsoluteDateProtocol> (lhs: T, rhs: T) -> Bool {
    lhs.equals(rhs: rhs)
}

public func -<T: AbsoluteDateProtocol> (lhs: T, rhs: T) -> BigDuration {
    lhs.difference(rhs: rhs)
}

public func +<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> T {
    lhs.adding(duration: rhs)
}

public func +<T: AbsoluteDateProtocol> (lhs: BigDuration, rhs: T) -> T {
    rhs + lhs
}

public func -<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> T {
    lhs.subtracting(duration: rhs)
}

public func +?<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> BigDuration {
    (lhs + rhs).representation
}

public func +?<T: AbsoluteDateProtocol> (lhs: BigDuration, rhs: T) -> BigDuration {
    rhs +? lhs
}

public func -?<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> BigDuration {
    (lhs - rhs).representation
}

public func -?<T: AbsoluteDateProtocol> (lhs: BigDuration, rhs: T) -> BigDuration {
    -(rhs -? lhs)
}

public func /?<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
    lhs.dividing(duration: rhs)
}

public func -!<T: AbsoluteDateProtocol> (lhs: T, rhs: T) -> BigDuration {
    lhs.differenceUnsafe(rhs: rhs)
}

public func +!<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> T {
    lhs.addingUnsafe(duration: rhs)
}

public func +!<T: AbsoluteDateProtocol> (lhs: BigDuration, rhs: T) -> T {
    rhs +! lhs
}

public func -!<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> T {
    lhs.subtractingUnsafe(duration: rhs)
}

public func +!?<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> BigDuration {
    (lhs +! rhs).representation
}

public func +!?<T: AbsoluteDateProtocol> (lhs: BigDuration, rhs: T) -> BigDuration {
    rhs +!? lhs
}

public func -!?<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> BigDuration {
    (lhs -! rhs).representation
}

public func -!?<T: AbsoluteDateProtocol> (lhs: BigDuration, rhs: T) -> BigDuration {
    -(rhs -!? lhs)
}

public func /!?<T: AbsoluteDateProtocol> (lhs: T, rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
    lhs.dividingUnsafe(duration: rhs)
}
