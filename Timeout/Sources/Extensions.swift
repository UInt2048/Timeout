//
//  Extensions.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/23.
//

import Foundation
import BigNum
internal import RealModule

extension Bool {
    var intValue: Int {
        return self ? 1 : 0
    }
}

extension Collection {
    // Returns the element at the specified index if it is within bounds, otherwise nil.
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

extension String {
    func splitStart(toLength length: Int) -> [Substring] {
        var substrings: [Substring] = []
        var remainingString = self[...]

        while true {
            let prefix = remainingString.prefix(length)
            if prefix.count == 0 { break }
            substrings.append(prefix)
            remainingString = remainingString.dropFirst(length)
        }

        return substrings
    }
    
    func splitEnd(toLength length: Int) -> [Substring] {
        var substrings: [Substring] = []
        var remainingString = self[...]
      
        while true {
            let prefix = remainingString.suffix(length)
            if prefix.count == 0 { break }
            substrings.insert(prefix, at: 0)
            remainingString = remainingString.dropLast(length)
        }
      
        return substrings
    }
}


extension TimeZone {
    static var GMT: TimeZone {
        if #available(macOS 13, iOS 16, tvOS 16, watchOS 9, *) {
            return .gmt
        }
        return TimeZone(secondsFromGMT: 0)!
    }
    
    static func offset(seconds: BigDuration) -> TimeZone {
        return TimeZone(secondsFromGMT: Int(seconds.timeComponents.seconds))!
    }
    
    static func TAI(date: any AbsoluteDateProtocol) -> TimeZone {
        return offset(seconds: DeltaT.global.getDTAI(date: TAIAbsoluteDate(date)))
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

extension RationalType {
    public var asMixedCorrected: (IntType, Self) {
        var (q, r) = self.asMixed
        if r < .zero {
            q -= 1
            r += 1
        }
        return (q, r)
    }
}

extension AbsoluteDateProtocol {
    func getGregorianYear() -> BigInt {
        let components = getGregorianDateComponents(self)
        let era = components.era!
        let year = components.year!
        return era == 1 ? year : -year + 1
    }

    func getDayOfGregorianYear() -> Int {
        let components = getGregorianDateComponents(self)
        let year = components.year!
        let month = components.month! - 1
        let day = Int(components.day!)

        let lengths = [31, 28 + (gregorianLeapYear(year) ? 1 : 0), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        return lengths[0 ..< month].reduce(0, +) + day
    }
 }

extension BigDuration {
    static func /? (_ lhs: BigDuration, _ rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        precondition(rhs.timeComponents.remainder == 0)
        let duration = rhs.timeComponents.seconds
        
        let (seconds, remainder) = lhs.timeComponents
        let days = seconds / duration
        let time = mod(seconds, duration)

        return (days, BigDuration(seconds: time, remainder: remainder))
    }
}

extension Date {
    var exactDescription: String {
        let calendar = getUTCCalendar(identifier: .gregorian)
        let components = BigDateComponents(calendar.dateComponents(in: TimeZone.GMT, from: self))
        let tuple = getCalendarTuple(components: components, identifier: .gregorian)
        // ulp is the distance to the next representable value, so halve for the confidence interval
        let error: BigDuration = .seconds(BigRational(timeIntervalSinceReferenceDate.ulp)) / 2
        return "\(tuple) ± \(error)"
    }
}
