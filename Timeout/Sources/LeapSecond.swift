//
//  LeapSecond.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/15.
//

import Foundation
private import TZDB

public final class LeapSecond: Sendable, CustomStringConvertible {
    let absoluteCF: CFAbsoluteDate
    let duration: BigDuration
    
    public init(_ absoluteCF: CFAbsoluteDate, duration: BigDuration) {
        self.absoluteCF = absoluteCF
        self.duration = duration
    }
    
    private convenience init(_ leapSecond: UnwrappedLeapSecond) {
        self.init(leapSecond.absoluteCF, duration: leapSecond.duration)
    }

    /*public var absoluteTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: absoluteCF)
    }*/
    
    public static var tzVersion: String {
        getTZVersion()
    }
    
    public static var leapSeconds: [LeapSecond] {
        getUnwrappedLeapSeconds(getLeapSecond()).map { LeapSecond($0) }
    }
    
    public var description: String {
        "Leap second of \(duration) at \(absoluteCF)"
    }
}

private extension LeapSecond {
    private typealias WrappedLeapSecond = [NSNumber] // (NSNumber, NSNumber)
    private typealias UnwrappedLeapSecond = (absoluteCF: CFAbsoluteDate, duration: BigDuration)

    private static func getUnwrappedLeapSeconds(_ leapSeconds: [WrappedLeapSecond]) -> [UnwrappedLeapSecond] {
        leapSeconds.map { leapSecond in
            let (date, value): (Int64, Int64) = (leapSecond[0].int64Value, leapSecond[1].int64Value)
            let absoluteCF: CFAbsoluteDate = CFAbsoluteDate(posix: .seconds(date), isPositiveLeapSecond: .zero)
            let duration: BigDuration = .seconds(value)
            return (absoluteCF, duration)
        }
    }
}

extension LeapSecond {
    // Proleptic leap seconds
    // Excerpted from Sauter (2025): https://www.systemeyescomputerstore.com/leap_seconds/proleptic_UTC.pdf
    //
    // Note: More accurate information on ΔT can be obtained from historic ΔT values at https://maia.usno.navy.mil/ser7/historic_deltat.data
    
    static let prolepticLeapSeconds: [LeapSecond] = [
        LeapSecond(gregorianCF(1870, 1, 1, .zero, hour: 0), duration: .seconds(-1)), // DTAI = -30
        LeapSecond(gregorianCF(1871, 1, 1, .zero, hour: 0), duration: .seconds(-1)),
        LeapSecond(gregorianCF(1872, 1, 1, .zero, hour: 0), duration: .seconds(-1)),
        LeapSecond(gregorianCF(1874, 1, 1, .zero, hour: 0), duration: .seconds(-1)),
        LeapSecond(gregorianCF(1876, 1, 1, .zero, hour: 0), duration: .seconds(-1)),
        
        LeapSecond(gregorianCF(1878, 7, 1, .zero, hour: 0), duration: .seconds(-1)), // DTAI = -35
        LeapSecond(gregorianCF(1881, 1, 1, .zero, hour: 0), duration: .seconds(-1)),
        
        LeapSecond(gregorianCF(1892, 7, 1, .zero, hour: 0), duration: .seconds(-1)), // DTAI = -37
        
        LeapSecond(gregorianCF(1897, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1898, 7, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -35
        LeapSecond(gregorianCF(1899, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1900, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1901, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1902, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1902, 7, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -30
        LeapSecond(gregorianCF(1903, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1904, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1904, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1905, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1906, 7, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -25
        LeapSecond(gregorianCF(1907, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1908, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1909, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1909, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1910, 7, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -20
        LeapSecond(gregorianCF(1911, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1912, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1912, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1913, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1914, 1, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -15
        LeapSecond(gregorianCF(1915, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1916, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1918, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1918, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1920, 1, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -10
        LeapSecond(gregorianCF(1922, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1924, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1940, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1942, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1944, 1, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = -5
        LeapSecond(gregorianCF(1946, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1949, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1951, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1955, 7, 1, .zero, hour: 0), duration: .seconds(1)),
                
        LeapSecond(gregorianCF(1957, 7, 1, .zero, hour: 0), duration: .seconds(1)),  // DTAI = 0
        LeapSecond(gregorianCF(1959, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1961, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1963, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1965, 1, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1966, 7, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = 5
        LeapSecond(gregorianCF(1967, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1968, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1969, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        LeapSecond(gregorianCF(1970, 7, 1, .zero, hour: 0), duration: .seconds(1)),
        
        LeapSecond(gregorianCF(1971, 7, 1, .zero, hour: 0), duration: .seconds(1)), // DTAI = 10
    ]
}

public struct FastLeapSecond: Sendable, CustomStringConvertible {
    let absoluteCF: CFAbsoluteDate
    let duration: BigDuration
    let dTAI: BigDuration
    
    var absoluteTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteTAI: absoluteCF.representation + dTAI)
    }
    
    public init(absoluteCF: CFAbsoluteDate, duration: BigDuration, dTAI: BigDuration) {
        self.absoluteCF = absoluteCF
        self.duration = duration
        self.dTAI = dTAI
    }
    
    public init(_ leapSecond: LeapSecond, dTAI: BigDuration) {
        self.absoluteCF = leapSecond.absoluteCF
        self.duration = leapSecond.duration
        self.dTAI = dTAI
    }
    
    public static func processLeapSeconds(_ leapSeconds: [LeapSecond], initialDTAI: BigDuration) -> [FastLeapSecond] {
        var result: [FastLeapSecond] = []
        var dTAI = initialDTAI
        for leapSecond in leapSeconds {
            dTAI += leapSecond.duration
            result.append(FastLeapSecond(leapSecond, dTAI: dTAI))
        }
        return result
    }
    
    public static func processLeapSeconds(_ leapSeconds: [LeapSecond], finalDTAI: BigDuration) -> [FastLeapSecond] {
        let initialDTAI = .seconds(10) - leapSeconds.reduce(.zero) { $0 + $1.duration }
        return processLeapSeconds(leapSeconds, initialDTAI: initialDTAI)
    }
    
    public static func initialDTAI(_ leapSeconds: [FastLeapSecond]) -> BigDuration {
        leapSeconds.first!.dTAI - leapSeconds.first!.duration
    }
    
    public var description: String {
        "Leap second of \(duration) at \(absoluteCF) (DTAI = \(dTAI))"
    }
}
