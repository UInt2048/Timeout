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
    
    init(duration: BigDuration) {
        self.representation = duration.representation
    }
}

public extension BigDuration {
    static func seconds(_ seconds: DurationRational) -> BigDuration {
        BigDuration(representation: seconds * SECONDS)
    }
    
    static func milliseconds(_ milliseconds: DurationRational) -> BigDuration {
        BigDuration(representation: milliseconds * MILLISECONDS)
    }
    
    static func microseconds(_ microseconds: DurationRational) -> BigDuration {
        BigDuration(representation: microseconds * MICROSECONDS)
    }
    
    static func nanoseconds(_ nanoseconds: DurationRational) -> BigDuration {
        BigDuration(representation: nanoseconds * NANOSECONDS)
    }
    
    static func attoseconds(_ attoseconds: DurationRational) -> BigDuration {
        BigDuration(representation: attoseconds * ATTOSECONDS)
    }
}

public extension BigDuration {
    static func seconds<T: BinaryInteger>(_ seconds: T) -> BigDuration {
        .seconds(DurationRational(seconds))
    }
    
    static func milliseconds<T: BinaryInteger>(_ milliseconds: T) -> BigDuration {
        .milliseconds(DurationRational(milliseconds))
    }
    
    static func microseconds<T: BinaryInteger>(_ microseconds: T) -> BigDuration {
        .microseconds(DurationRational(microseconds))
    }
    
    static func nanoseconds<T: BinaryInteger>(_ nanoseconds: T) -> BigDuration {
        .nanoseconds(DurationRational(nanoseconds))
    }
    
    static func attoseconds<T: BinaryInteger>(_ attoseconds: T) -> BigDuration {
        .attoseconds(DurationRational(attoseconds))
    }
}

public extension BigDuration {
    init(attoseconds: DurationRational) {
        self.init(duration: .attoseconds(attoseconds))
    }
    
    init(seconds: DurationRational) {
        self.init(duration: .seconds(seconds))
    }
    
    init<T: BinaryInteger>(seconds: T, remainder: DurationRational = .zero) {
        self.init(seconds: DurationRational(seconds) + remainder)
    }
    
    init<T: BinaryInteger>(seconds: T, attoseconds: T) {
        self.init(duration: .seconds(seconds) + .attoseconds(attoseconds))
    }
    
    init<T: BinaryInteger>(attoseconds: T) {
        self.init(duration: .attoseconds(attoseconds))
    }
    
    init(machTicks: DurationRational) {
        let nano = machTicks * DurationRational(DeltaT.global.timebase_info.numer) / DurationRational(DeltaT.global.timebase_info.denom)
        self.init(duration: .nanoseconds(nano))
    }
    
    init<T: BinaryInteger>(machTicks: T) {
        self.init(machTicks: DurationRational(machTicks))
    }
}

public typealias DurationComponents = (seconds: DurationInteger, remainder: DurationRational)

extension BigDuration: CustomStringConvertible {
    public var components: DurationComponents {
        let (seconds, remainder) = (representation / BigDuration.SECONDS).asMixed
        return (seconds, remainder)
    }
    
    public var timeComponents: DurationComponents {
        let (seconds, remainder) = (representation / BigDuration.SECONDS).asMixedCorrected
        return (seconds, remainder)
    }

    public var exactTimeInterval: DurationRational {
        return representation / BigDuration.SECONDS
    }
    
    // Be careful, this conversion loses information
    public var closestTimeInterval: Double {
        return exactTimeInterval.asDouble
    }
    
    public var description: String {
        let (s, r) = self.timeComponents
        let n = r * 1_000_000_000
        let seconds = "\(format(value: s)) second\(s == 1 ? "" : "s")"
        let nanoseconds = "\(format(value: n)) nanosecond\(n == 1 ? "" : "s")"
        
        if n == 0 {
            return seconds
        }
        if s == 0 {
            return nanoseconds
        }
        return "\(seconds), \(nanoseconds)"
    }
}

func format(duration: BigDuration) -> String {
    /*let (s, r) = duration.timeComponents
    let n = r * 1_000_000_000
    let seconds = "\(s) second\(s == 1 ? "" : "s")"
    let nanoseconds = "\(format(value: n)) nanosecond\(n == 1 ? "" : "s")"
    
    if n == 0 {
        return seconds
    }
    if s == 0 {
        return nanoseconds
    }
    return "\(seconds), \(nanoseconds)"*/
    return format(value: duration.representation, precision: 9) + " seconds"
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
