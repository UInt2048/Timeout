//
//  DeltaT.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/01.
//

import Foundation
@preconcurrency private import SwiftCSV
import BigNum
import Algorithms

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
    
    var fullLeapSecondRange: (begin: CFAbsoluteDate, end: CFAbsoluteDate) {
        (prolepticLeapSeconds.first!.absoluteCF, leapSecondRange.end)
    }
    
    // Raw data
    let leapSeconds: [FastLeapSecond]
    let prolepticLeapSeconds: [FastLeapSecond]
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
        leapSeconds = FastLeapSecond.processLeapSeconds(LeapSecond.leapSeconds, initialDTAI: .seconds(10))
        prolepticLeapSeconds = FastLeapSecond.processLeapSeconds(LeapSecond.prolepticLeapSeconds, finalDTAI: .seconds(10))
        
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
        precondition(date >= prolepticLeapSeconds.first!.absoluteCF, { date.description }())
        precondition(date <= leapSecondRange.end, { date.description }())
        
        guard (date >= leapSecondRange.begin) else {
            return getProlepticDTAI(date: date)
        }
        return getCurrentDTAI(date: date)
    }
    
    // DTAI = TAI - UTC
    // Equals count of positive leap seconds minus negative leap seconds exactly
    func getDTAI(date: TAIAbsoluteDate) -> BigDuration {
        precondition(date >= prolepticLeapSeconds.first!.absoluteTAI, { date.description }())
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
        guard (date >= prolepticLeapSeconds.first!.absoluteCF && date <= leapSecondRange.end) else {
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
        if (date < prolepticLeapSeconds.first!.absoluteCF || date > leapSecondRange.end) {
            source = .formulaExtrapolation
        }
        
        // (TT - UTC) - (UT1 - UTC)
        return (dTT - dUT1, source)
    }
}

extension DeltaT {
    private func getProlepticDTAI(date: CFAbsoluteDate) -> BigDuration {
        precondition(date >= prolepticLeapSeconds.first!.absoluteCF, { date.description }())
        precondition(date < leapSecondRange.begin, { date.description }())
        
        let index = prolepticLeapSeconds.partitioningIndex { $0.absoluteCF > date }
        return prolepticLeapSeconds[safe: index - 1]?.dTAI ?? FastLeapSecond.initialDTAI(prolepticLeapSeconds)
    }
    
    private func getCurrentDTAI(date: CFAbsoluteDate) -> BigDuration {
        precondition(date >= leapSecondRange.begin, { date.description }())
        precondition(date <= leapSecondRange.end, { date.description }())
        
        let index = leapSeconds.partitioningIndex { $0.absoluteCF > date }
        return leapSeconds[safe: index - 1]?.dTAI ?? FastLeapSecond.initialDTAI(leapSeconds)
    }
    
    private func getProlepticDTAI(date: TAIAbsoluteDate) -> BigDuration {
        precondition(date >= prolepticLeapSeconds.first!.absoluteTAI, { date.description }())
        precondition(date < TAIAbsoluteDate(absoluteCF: leapSecondRange.begin), { date.description }())
        
        let index = prolepticLeapSeconds.partitioningIndex { $0.absoluteTAI > date }
        return prolepticLeapSeconds[safe: index - 1]?.dTAI ?? FastLeapSecond.initialDTAI(prolepticLeapSeconds)
    }
    
    private func getCurrentDTAI(date: TAIAbsoluteDate) -> BigDuration {
        precondition(date >= TAIAbsoluteDate(absoluteCF: leapSecondRange.begin), { date.description }())
        precondition(date <= TAIAbsoluteDate(absoluteCF: leapSecondRange.end), { date.description }())
        
        let index = leapSeconds.partitioningIndex { $0.absoluteTAI > date }
        return leapSeconds[safe: index - 1]?.dTAI ?? FastLeapSecond.initialDTAI(leapSeconds)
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
