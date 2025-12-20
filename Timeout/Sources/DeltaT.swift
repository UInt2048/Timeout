//
//  DeltaT.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/01.
//

import Foundation
@preconcurrency private import SwiftCSV
import BigNum

enum DUT1Source: String {
    /// Final IERS Bulletin B values
    case finalObservation = "Final observation"
    /// IERS Bulletin A values or preliminary IERS Bulletin B values
    case rapidObservation = "Rapid observation"
    /// IERS predictions of future values
    case iersPrediction = "IERS prediction"
    /// DUT1 unknown, but omission has error of ±0.9 second due to past/proleptic leap second data
    case leapSecond = "Leap second"
    /// Polynomial extrapolations outside of the data
    case formulaExtrapolation = "Formula extrapolation"
    
    init(_ string: String) {
        switch string {
        case "B":
            self = .finalObservation
        case "I":
            self = .rapidObservation
        case "P":
            self = .iersPrediction
        default:
            self = .formulaExtrapolation
        }
    }
}

class DeltaT {
    static let global = DeltaT()
    
    let timebase_info: mach_timebase_info_data_t
    let leapSecondRange: (begin: CFAbsoluteDate, end: CFAbsoluteDate)
    let dUT1DataRange: (begin: CFAbsoluteDate, end: CFAbsoluteDate)
    
    // Raw data
    let leapSeconds: [LeapSecond]
    private let dUT1CSV: CSV<Enumerated>
    
    // Does not change: TT - TAI = 32.184 s
    private let TTOffsetFromTAI: BigDuration = .seconds(32) + .milliseconds(184)
    
    // Parser for DUT1 CSV to help constructor
    private typealias DUT1Row = (absoluteCF: CFAbsoluteDate, dUT1: BigDuration, source: DUT1Source)
    private static func parseDUT1Row(row: [String]) -> DUT1Row {
        return (absoluteCF: CFAbsoluteDate(absoluteCF: .seconds(Int64(row[0])!), isPositiveLeapSecond: .zero),
                dUT1: .nanoseconds(Int64(row[1])!),
                source: DUT1Source(row[2]))
    }
    
    init() {
        // Mach tick ratio shouldn't change, so initialize that here too
        var s_timebase_info = mach_timebase_info_data_t()
        mach_timebase_info(&s_timebase_info)
        timebase_info = s_timebase_info
        
        // Get leap seconds
        // Note to humans: This can be compared against https://hpiers.obspm.fr/iers/bul/bulc/Leap_Second.dat or https://data.iana.org/time-zones/data/leap-seconds.list
        leapSeconds = LeapSecond.leapSeconds
        let tzVersionYear = Int64(LeapSecond.tzVersion.components(separatedBy: CharacterSet.decimalDigits.inverted).joined())!
        
        // Read DUT1 CSV
        guard let filepath: String = Bundle.main.path(forResource: "dut1", ofType: "csv") else {
            preconditionFailure()
        }
        let file = URL(fileURLWithPath: filepath)
        guard let csvFile: CSV = try? CSV<Enumerated>(url: file, loadColumns: false) else {
            preconditionFailure()
        }
        dUT1CSV = csvFile
        
        // Set up DUT1 range
        let beginDate = DeltaT.parseDUT1Row(row: dUT1CSV.rows.first!).absoluteCF
        let endDate = DeltaT.parseDUT1Row(row: dUT1CSV.rows.last!).absoluteCF
        dUT1DataRange = (beginDate, endDate)
        
        // Set up leap second range
        let lastLeapSecond = leapSeconds.last!.absoluteCF
        // Conservative estimate of validity
        // We know the information must be valid in the year it's produced and leap seconds are known 6 months in advance
        let tzConservative = gregorianCF(tzVersionYear, 6, 30, hour: 23, minute: 59, second: 59, fraction: .nanoseconds(999_999_999))
        let leapSecondRangeEstimator = max(tzConservative, lastLeapSecond, dUT1DataRange.end)
        
        // Set up leap second range
        leapSecondRange = (
            // The first element of the leap seconds array is the leap second on July 1, 1972
            // However, the leap second system is valid from January 1, 1972
            gregorianCF(1972, 1, 1, .zero, hour: 0),
            leapSecondRangeEstimator
        )
        
        // Test cases
        precondition(leapSecondRange.begin == gregorianCF(1972, 1, 1, .zero, hour: 0))
        precondition(getDTAI(date: leapSecondRange.begin) == .seconds(10))

        precondition(getDTAI(date: gregorianCF(2015, 7, 1, .seconds(1), hour: 0)) == .seconds(35))
        precondition(getDTAI(date: gregorianCF(2015, 7, 1, .zero, hour: 0)) == .seconds(36))

        precondition(getDTAI(date: gregorianCF(2017, 1, 1, .seconds(1), hour: 0)) == .seconds(36))
        precondition(getDTAI(date: gregorianCF(2017, 1, 1, .zero, hour: 0)) == .seconds(37))
    }
}

extension DeltaT {
    private func parseDUT1Row(index: Int) -> DUT1Row {
        return DeltaT.parseDUT1Row(row: dUT1CSV.rows[index])
    }
    
    // DTAI = TAI - UTC
    // Equals count of positive leap seconds minus negative leap seconds exactly
    func getDTAI(date: CFAbsoluteDate) -> BigDuration {
        precondition(date >= DeltaT.prolepticLeapSeconds.first!.absoluteCF, { date.description }())
        precondition(date <= leapSecondRange.end, { date.description }())
        
        guard (date >= leapSecondRange.begin) else {
            return getProlepticDTAI(date: date)
        }
        return getCurrentDTAI(date: date)
    }
    
    // DTAI = TAI - UTC
    // Equals count of positive leap seconds minus negative leap seconds exactly
    func getDTAI(date: TAIAbsoluteDate) -> BigDuration {
        precondition(date >= DeltaT.prolepticLeapSeconds.first!.absoluteTAI, { date.description }())
        precondition(date <= TAIAbsoluteDate(absoluteCF: leapSecondRange.end), { date.description }())
        
        guard (date >= TAIAbsoluteDate(absoluteCF: leapSecondRange.begin)) else {
            return getProlepticDTAI(date: date)
        }
        return getCurrentDTAI(date: date)
    }
    
    // DUT1 = UT1 - UTC
    func getDUT1(date: CFAbsoluteDate) -> (duration: BigDuration, source: DUT1Source) {
        guard (date >= dUT1DataRange.begin && date <= dUT1DataRange.end) else {
            // UTC is a sufficient estimate of UT1 if we have no other information
            return (.zero, .leapSecond)
        }
        return getDUT1FromData(date: date)
    }
    
    // DTT = TT - UTC
    func getDTT(date: CFAbsoluteDate) -> BigDuration {
        guard (date >= DeltaT.prolepticLeapSeconds.first!.absoluteCF && date <= leapSecondRange.end) else {
            return extrapolateDeltaT(date: date)
        }
        
        // (TT - TAI) + (TAI - UTC)
        return TTOffsetFromTAI + getDTAI(date: date)
    }

    // ΔT = TT - UT1
    func getDeltaT(date: CFAbsoluteDate) -> (duration: BigDuration, source: DUT1Source) {
        let dTT = getDTT(date: date)
        var (dUT1, source) = getDUT1(date: date)
        
        // If getDTT uses formula extrapolation, return the correct source
        if (date < DeltaT.prolepticLeapSeconds.first!.absoluteCF || date > leapSecondRange.end) {
            source = .formulaExtrapolation
        }
        
        // (TT - UTC) - (UT1 - UTC)
        return (dTT - dUT1, source)
    }
}

extension DeltaT {
    private func getProlepticDTAI(date: CFAbsoluteDate) -> BigDuration {
        precondition(date >= DeltaT.prolepticLeapSeconds.first!.absoluteCF, { date.description }())
        precondition(date < leapSecondRange.begin, { date.description }())
        
        let index: Int = DeltaT.prolepticLeapSeconds.firstIndex { $0.absoluteCF > date } ?? DeltaT.prolepticLeapSeconds.count
        let observedSeconds: BigDuration = DeltaT.prolepticLeapSeconds[0 ..< index].map{ $0.duration }.reduce(.zero, +)
        return observedSeconds + DeltaT.prolepticStartingDTAI
    }
    
    private func getCurrentDTAI(date: CFAbsoluteDate) -> BigDuration {
        precondition(date >= leapSecondRange.begin, { date.description }())
        precondition(date <= leapSecondRange.end, { date.description }())
        
        let index: Int = leapSeconds.firstIndex { $0.absoluteCF > date } ?? leapSeconds.count
        let observedSeconds: BigDuration = leapSeconds[0 ..< index].map{ $0.duration }.reduce(.zero, +)
        return observedSeconds + .seconds(10)
    }
    
    private func getProlepticDTAI(date: TAIAbsoluteDate) -> BigDuration {
        precondition(date >= DeltaT.prolepticLeapSeconds.first!.absoluteTAI, { date.description }())
        precondition(date < TAIAbsoluteDate(absoluteCF: leapSecondRange.begin), { date.description }())
        
        let index: Int = DeltaT.prolepticLeapSeconds.firstIndex { $0.absoluteTAI > date } ?? DeltaT.prolepticLeapSeconds.count
        let observedSeconds: BigDuration = DeltaT.prolepticLeapSeconds[0 ..< index].map{ $0.duration }.reduce(.zero, +)
        return observedSeconds + DeltaT.prolepticStartingDTAI
    }
    
    private func getCurrentDTAI(date: TAIAbsoluteDate) -> BigDuration {
        precondition(date >= TAIAbsoluteDate(absoluteCF: leapSecondRange.begin), { date.description }())
        precondition(date <= TAIAbsoluteDate(absoluteCF: leapSecondRange.end), { date.description }())
        
        let index: Int = leapSeconds.firstIndex { $0.absoluteTAI > date } ?? leapSeconds.count
        let observedSeconds: BigDuration = leapSeconds[0 ..< index].map{ $0.duration }.reduce(.zero, +)
        return observedSeconds + .seconds(10)
    }
    
    // Warning: DUT1 during a leap second is treated equal to the value after the leap second
    private func getDUT1FromData(date: CFAbsoluteDate) -> (duration: BigDuration, source: DUT1Source) {
        precondition(date >= dUT1DataRange.begin, { date.description }())
        precondition(date <= dUT1DataRange.end, { date.description }())
        
        let seconds = date.representation.timeComponents.seconds
        
        // Rows are equally spaced, so we can just compute the row number
        let firstRowTime: DurationInteger = parseDUT1Row(index: 0).absoluteCF.timeComponents.seconds
        let secondRowTime: DurationInteger = parseDUT1Row(index: 1).absoluteCF.timeComponents.seconds
        let rowIndex: DurationInteger = (seconds - firstRowTime) / (secondRowTime - firstRowTime)
        
        precondition(rowIndex >= 0 && rowIndex < dUT1CSV.rows.count)
        
        let row = parseDUT1Row(index: Int(rowIndex))
        return (row.dUT1, row.source)
    }
    
    private func extrapolateDeltaT(date: any AbsoluteDateProtocol) -> BigDuration {
        // If we don't have any data, use polynomial extrapolation
        let u = (getGregorianDateComponents(date).year! - 1820) / 100
        return .seconds(32 * u * u) - .seconds(20)
    }
}

extension DeltaT {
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
    
    static var prolepticStartingDTAI: BigDuration {
        .seconds(10) - DeltaT.prolepticLeapSeconds.map{ $0.duration }.reduce(.zero, +)
    }
    
    var fullLeapSecondRange: (begin: CFAbsoluteDate, end: CFAbsoluteDate) {
        (DeltaT.prolepticLeapSeconds.first!.absoluteCF, leapSecondRange.end)
    }
}
