//
//  DurationPolyfill.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/30.
//

import BigNum
internal import Darwin

public typealias DurationInteger = BigInt
public typealias DurationRational = BigRational

public func durationRational(_ num: DurationInteger, _ denom: DurationInteger) -> DurationRational {
    num.over(denom)
}

public func durationRational<T: BinaryInteger>(_ num: T, _ denom: T) -> DurationRational {
    durationRational(DurationInteger(num), DurationInteger(denom))
}

public protocol BigDurationProtocol: Sendable, Comparable, Equatable, AdditiveArithmetic {
    static func / (lhs: Self, rhs: DurationInteger) -> Self

    static func /= (lhs: inout Self, rhs: DurationInteger)

    static func * (lhs: Self, rhs: DurationInteger) -> Self

    static func *= (lhs: inout Self, rhs: DurationInteger)

    static func / (lhs: Self, rhs: Self) -> DurationRational
    
    static prefix func - (_ self: Self) -> Self
}

public struct BigDuration: Sendable {
    public var representation: DurationRational
    
    static let SECONDS: DurationInteger = 1
    static let MILLISECONDS = durationRational(1, 1_000)
    static let MICROSECONDS = durationRational(1, 1_000_000)
    static let NANOSECONDS = durationRational(1, 1_000_000_000)
    static let ATTOSECONDS = durationRational(1, 1_000_000_000_000_000_000)
    
    fileprivate nonisolated init(representation: DurationRational) {
        self.representation = representation
    }
    
    init(attoseconds: DurationRational) {
        self.init(representation: attoseconds * BigDuration.ATTOSECONDS)
    }
    
    init<T: BinaryInteger>(attoseconds: T) {
        self.init(attoseconds: DurationRational(attoseconds))
    }

    init(seconds: DurationRational, attoseconds: DurationRational = .zero) {
        self.init(representation: seconds * BigDuration.SECONDS + attoseconds * BigDuration.ATTOSECONDS)
    }
    
    init(seconds: DurationInteger, attoseconds: DurationRational = .zero) {
        self.init(seconds: DurationRational(seconds), attoseconds: attoseconds)
    }
    
    init<T: BinaryInteger>(seconds: T, attoseconds: T) {
        self.init(seconds: DurationRational(seconds), attoseconds: DurationRational(attoseconds))
    }
    
    init(machTicks: DurationRational) {
        let nano = machTicks * DurationRational(DeltaT.global.timebase_info.numer) / DurationRational(DeltaT.global.timebase_info.denom)
        self.init(representation: nano * BigDuration.NANOSECONDS)
    }
    
    init<T: BinaryInteger>(machTicks: T) {
        self.init(machTicks: DurationRational(machTicks))
    }
}

extension BigDuration {
    public static func seconds<T: BinaryInteger>(_ seconds: T) -> BigDuration {
        BigDuration(representation: DurationRational(seconds) * SECONDS)
    }
    
    public static func milliseconds<T: BinaryInteger>(_ milliseconds: T) -> BigDuration {
        BigDuration(representation: DurationRational(milliseconds) * MILLISECONDS)
    }
    
    public static func microseconds<T: BinaryInteger>(_ microseconds: T) -> BigDuration {
        BigDuration(representation: DurationRational(microseconds) * MICROSECONDS)
    }
    
    public static func nanoseconds<T: BinaryInteger>(_ nanoseconds: T) -> BigDuration {
        BigDuration(representation: DurationRational(nanoseconds) * NANOSECONDS)
    }
    
    public static func attoseconds<T: BinaryInteger>(_ attoseconds: T) -> BigDuration {
        BigDuration(representation: DurationRational(attoseconds) * ATTOSECONDS)
    }
}

public typealias DurationComponents = (seconds: DurationInteger, attoseconds: DurationRational)

extension BigDuration: CustomStringConvertible {
    public var components: DurationComponents {
        let (seconds, remainder) = (representation / BigDuration.SECONDS).asMixed
        return (seconds, remainder / BigDuration.ATTOSECONDS)
    }
    
    public var timeComponents: DurationComponents {
        let (seconds, remainder) = (representation / BigDuration.SECONDS).asMixedCorrected
        return (seconds, remainder / BigDuration.ATTOSECONDS)
    }
    
    public var timeNanoseconds: (nanoseconds: DurationInteger, remainder: DurationRational) {
        (timeComponents.attoseconds / 1_000_000_000).asMixed
    }
    
    public var exactTimeInterval: DurationRational {
        return representation / BigDuration.SECONDS
    }
    
    // Be careful, this conversion loses information
    public var closestTimeInterval: Double {
        return exactTimeInterval.asDouble
    }
    
    public var description: String {
        let (s, a) = self.timeComponents
        let seconds = "\(format(value: s)) second\(s == 1 ? "" : "s")"
        let attoseconds = "\(format(value: a)) attosecond\(a == 1 ? "" : "s")"
        
        if a == 0 {
            return seconds
        }
        if s == 0 {
            return attoseconds
        }
        return "\(seconds), \(attoseconds)"
    }
}

func format(duration: BigDuration) -> String {
    let (s, _) = duration.timeComponents
    let (n, _) = duration.timeNanoseconds
    let seconds = "\(s) second\(s == 1 ? "" : "s")"
    let nanoseconds = "\(format(value: n)) nanosecond\(n == 1 ? "" : "s")"
    
    if n == 0 {
        return seconds
    }
    if s == 0 {
        return nanoseconds
    }
    return "\(seconds), \(nanoseconds)"
}

extension BigDuration: nonisolated Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.representation == rhs.representation
    }
}

extension BigDuration: nonisolated Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.representation < rhs.representation
    }
}

extension BigDuration: nonisolated AdditiveArithmetic {
    public static var zero: Self {
        BigDuration(representation: 0)
    }
    
    nonisolated public static func + (lhs: Self, rhs: Self) -> Self {
        BigDuration(representation: lhs.representation + rhs.representation)
    }
    
    nonisolated public static func - (lhs: Self, rhs: Self) -> Self {
        BigDuration(representation: lhs.representation - rhs.representation)
    }
}

extension BigDuration: nonisolated BigDurationProtocol {
    static func / (lhs: Self, rhs: DurationRational) -> Self {
        BigDuration(representation: lhs.representation / rhs)
    }

    static func /= (lhs: inout Self, rhs: DurationRational) {
        lhs.representation = lhs.representation / rhs
    }

    static func * (lhs: Self, rhs: DurationRational) -> Self {
        BigDuration(representation: lhs.representation * rhs)
    }

    static func *= (lhs: inout Self, rhs: DurationRational) {
        lhs.representation = lhs.representation * rhs
    }

    public static func / (lhs: Self, rhs: Self) -> DurationRational {
        lhs.representation / rhs.representation
    }
    
    public static prefix func - (_ self: BigDuration) -> BigDuration {
        return .zero - self
    }
}

extension BigDuration {
    public static func /<T: BinaryInteger> (lhs: Self, rhs: T) -> Self {
        lhs / DurationRational(rhs)
    }

    public static func /=<T: BinaryInteger> (lhs: inout Self, rhs: T) {
        lhs /= DurationRational(rhs)
    }

    public static func *<T: BinaryInteger> (lhs: Self, rhs: T) -> Self {
        lhs * DurationRational(rhs)
    }

    public static func *=<T: BinaryInteger> (lhs: inout Self, rhs: T) {
        lhs *= DurationRational(rhs)
    }
}
