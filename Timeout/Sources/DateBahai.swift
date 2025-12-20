//
//  DateBahai.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation

// Tabular data from https://bahai-library.com/pdf/uhj/uhj_bahai_dates_172-221.pdf
func bahaiDeferredYear<T: BinaryInteger>(_ gregorian: T) -> Int {
    // Expected behavior that table does not exist before 2015
    if gregorian < 2015 {
        return 0
    }
    
    // 2055 ..< 2064 all are -1, so return that for years beyond the table as well
    if gregorian > 2055 {
        return -1
    }
    
    // 2015, 2019, 2023, 2027, 2031, 2035, 2039, 2043, 2047, 2051, 2055
    if mod(gregorian, 4) == 3 {
        return 0
    }
    
    switch gregorian {
    case 2018:
        fallthrough
    case 2022:
        fallthrough
    case 2026:
        return 0
    default:
        return -1
    }
}

func bahaiLeapYear<T: BinaryInteger>(_ gregorian: T) -> Bool {
    
    let lastYear = bahaiDeferredYear(gregorian - 1)
    let thisYear = bahaiDeferredYear(gregorian)

    if lastYear < thisYear {
        // Last year starts later than this year, so it must be a leap year
        return true
    }
    
    if lastYear > thisYear {
        // Last year starts earlier than this year, so we must be deferring a leap year
        return false
    }
    
    // Next year starts at the same time, so the Gregorian value should hold
    let gregorianVal = gregorianLeapYear(gregorian)
    return gregorianVal
}
