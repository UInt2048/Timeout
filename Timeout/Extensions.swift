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

extension LeapSecond {
    var absoluteDate: AbsoluteDate {
        AbsoluteDate(timeIntervalSinceReferenceDate: .seconds(getDate()) - .seconds(978307200))
    }
    
    var duration: Duration {
        .seconds(getValue())
    }
    
    convenience init(_ absoluteDate: AbsoluteDate, duration: Duration) {
        self.init(date: Int(absoluteDate.timeIntervalSinceReferenceDate.timeComponents.seconds) + 978307200,
                  value: duration.timeComponents.seconds)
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
        if #available(iOS 16, macOS 13, *) {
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
