//
//  Extensions.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/23.
//

import Foundation

extension Bool {
    var intValue: Int {
        return self ? 1 : 0
    }
}

public extension LeapSecond {
    var absoluteDate: AbsoluteDate {
        AbsoluteDate(absoluteTime: .seconds(getDate()) + .seconds(978307200))
    }
    
    var absoluteTime: AbsoluteTime {
        absoluteDate.absoluteTime
    }
    
    var duration: Duration {
        .seconds(getValue())
    }
    
    @objc override var description: String {
        return "Leap second of \(format(duration: duration)) on \(absoluteDate)"
    }
    
    convenience init(_ absoluteDate: AbsoluteDate, duration: Duration) {
        self.init(date: Int((absoluteDate.absoluteTime - .seconds(978307200)).timeComponents.seconds), value: duration.timeComponents.seconds)
    }
}

extension Collection {
    // Returns the element at the specified index if it is within bounds, otherwise nil.
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

extension TimeZone {
    static var GMT: TimeZone {
        if #available(macOS 13, iOS 16, tvOS 16, watchOS 9, *) {
            return .gmt
        }
        return TimeZone(secondsFromGMT: 0)!
    }
}

extension Int {
    var romanNumeral: String {
        var integerValue = self
        // Roman numerals cannot be represented in integers greater than 3999
        if self >= 4000 {
            return "Invalid input (greater than 3999)"
        }
        // Roman numerals do not represent values less than 1
        if self < 1 {
            return "Invalid input (less than 1)"
        }
        var numeralString = ""
        let mappingList: [(number: Int, roman: String)] = [(1000, "M"), (900, "CM"), (500, "D"), (400, "CD"), (100, "C"), (90, "XC"), (50, "L"), (40, "XL"), (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")]
        for mapping in mappingList {
            while (integerValue >= mapping.number) {
                integerValue -= mapping.number
                numeralString += mapping.roman
            }
        }
        return numeralString
    }
}

import UInt128

public typealias DurationComponents = (seconds: Int64, attoseconds: Int64)

public extension Duration {
    init(secondsComponent: Int64, nanoseconds: Int64) {
        self.init(secondsComponent: secondsComponent, attosecondsComponent: 1_000_000_000 * nanoseconds)
    }
    
    init(machTicks: UInt64) {
        let attoseconds: Int128 = Int128(1_000_000_000) * Int128(machTicks) *
            Int128(DeltaT.global.timebase_info.numer) / Int128(DeltaT.global.timebase_info.denom)
        self.init(attoseconds: attoseconds)
    }
    
    /// The composite components of the `Duration`.
    ///
    /// This is intended for facilitating conversions to existing time types. The
    /// attoseconds value will not exceed 1e18 or be lower than 0.

    var timeComponents: DurationComponents {
        var (seconds, attoseconds) = self.components
        
        if attoseconds < 0 {
            seconds -= 1
            attoseconds += 1_000_000_000_000_000_000
        }
        
        return (seconds, attoseconds)
    }
}

extension AbsoluteDate {
    func getGregorianYear() -> Int {
        let components = getGregorianDateComponents(date: self)
        let era = components.era!
        let year = components.year!
        return era == 1 ? year : -year + 1
    }
    
    func getDayOfGregorianYear() -> Int {
        let components = getGregorianDateComponents(date: self)
        let year = components.year!
        let month = components.month!
        let day = components.day!
        
        let lengths = [31, 28 + (gregorianLeapYear(year) ? 1 : 0), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        return lengths[0 ..< month].reduce(0, +) + day
    }
}
