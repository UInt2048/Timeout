//
//  DeltaT.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/01.
//

import Foundation
import SwiftCSV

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
    let leapSecondRange: (begin: AbsoluteDate, end: AbsoluteDate)
    let dUT1DataRange: (begin: AbsoluteDate, end: AbsoluteDate)
    
    // Raw data
    let leapSeconds: [LeapSecond]
    private let dUT1CSV: CSV<Enumerated>
    
    // Does not change: TT - TAI = 32.184 s
    private let TTOffsetFromTAI: Duration = .seconds(32) + .milliseconds(184)
    
    // Parser for DUT1 CSV to help constructor
    private typealias DUT1Row = (time: AbsoluteTime, dUT1: Duration, source: DUT1Source)
    private static func parseDUT1Row(row: [String]) -> DUT1Row {
        return (time: .seconds(Int64(row[0])!),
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
        leapSeconds = LeapSecond.getLeapSeconds()
        let tzVersionYear = Int64(LeapSecond.getTZVersion().components(separatedBy: CharacterSet.decimalDigits.inverted).joined())!
        
        // Read DUT1 CSV
        guard let filepath: String = Bundle.main.path(forResource: "dut1", ofType: "csv") else {
            precondition(false)
        }
        let file = URL(fileURLWithPath: filepath)
        guard let csvFile: CSV = try? CSV<Enumerated>(url: file, loadColumns: false) else {
            precondition(false)
        }
        dUT1CSV = csvFile
        
        // Set up DUT1 range
        let beginTime = DeltaT.parseDUT1Row(row: dUT1CSV.rows.first!).time
        let endTime = DeltaT.parseDUT1Row(row: dUT1CSV.rows.last!).time
        let beginDate = AbsoluteDate(timeIntervalSinceReferenceDate: beginTime)
        let endDate = AbsoluteDate(timeIntervalSinceReferenceDate: endTime)
        dUT1DataRange = (beginDate, endDate)
        
        // Set up leap second range
        let lastLeapSecond = leapSeconds.last!.absoluteDate
        // Conservative estimate of validity
        // We know the information must be valid in the year it's produced and leap seconds are known 6 months in advance
        let tzConservative = setGregorianDate(tzVersionYear, 7, 1, hour: 0)
        let leapSecondRangeEstimator = max(tzConservative, lastLeapSecond, dUT1DataRange.end)
        
        // Set up leap second range
        leapSecondRange = (
            // The first element of the leap seconds array is the leap second on July 1, 1972
            // However, the leap second system is valid from January 1, 1972
            setGregorianDate(1972, 1, 1, hour: 0),
            leapSecondRangeEstimator
        )
        
        // Test cases
        precondition(leapSecondRange.begin == setGregorianDate(1972, 1, 1, hour: 0))
        precondition(getDTAI(date: leapSecondRange.begin) == .seconds(10))
        precondition(getDTAI(date: setGregorianDate(2015, 7, 1, hour: 0)) == .seconds(36))
        precondition(getDTAI(date: setGregorianDate(2017, 1, 1, hour: 0)) == .seconds(37))
    }
}

extension DeltaT {
    private func parseDUT1Row(index: Int64) -> DUT1Row {
        return DeltaT.parseDUT1Row(row: dUT1CSV.rows[Int(index)])
    }
    
    // DTAI = TAI - UTC
    // Equals count of positive leap seconds minus negative leap seconds exactly
    func getDTAI(date: AbsoluteDate) -> Duration {
        precondition(date >= DeltaT.prolepticLeapSeconds.first!.absoluteDate)
        precondition(date <= leapSecondRange.end)
        
        guard (date >= leapSecondRange.begin) else {
            return getProlepticDTAI(date: date)
        }
        return getCurrentDTAI(date: date)
    }
    
    // DUT1 = UT1 - UTC
    func getDUT1(date: AbsoluteDate) -> (duration: Duration, source: DUT1Source) {
        guard (date >= dUT1DataRange.begin && date <= dUT1DataRange.end) else {
            // UTC is a sufficient estimate of UT1 if we have no other information
            return (.zero, .leapSecond)
        }
        return getDUT1FromData(date: date)
    }
    
    // DTT = TT - UTC
    func getDTT(date: AbsoluteDate) -> Duration {
        guard (date >= DeltaT.prolepticLeapSeconds.first!.absoluteDate && date <= leapSecondRange.end) else {
            return extrapolateDeltaT(date: date)
        }
        
        // (TT - TAI) + (TAI - UTC)
        return TTOffsetFromTAI + getDTAI(date: date)
    }

    // ΔT = TT - UT1
    func getDeltaT(date: AbsoluteDate) -> (duration: Duration, source: DUT1Source) {
        let dTT = getDTT(date: date)
        var (dUT1, source) = getDUT1(date: date)
        
        // If getDTT uses formula extrapolation, return the correct source
        if (date < DeltaT.prolepticLeapSeconds.first!.absoluteDate || date > leapSecondRange.end) {
            source = .formulaExtrapolation
        }
        
        // (TT - UTC) - (UT1 - UTC)
        return (dTT - dUT1, source)
    }
}

extension DeltaT {
    private func getProlepticDTAI(date: AbsoluteDate) -> Duration {
        precondition(date >= DeltaT.prolepticLeapSeconds.first!.absoluteDate)
        precondition(date < leapSecondRange.begin)
        
        let index: Int = DeltaT.prolepticLeapSeconds.firstIndex { $0.absoluteDate > date } ?? DeltaT.prolepticLeapSeconds.count
        let observedSeconds: Duration = leapSeconds[0 ..< index].map{ $0.duration }.reduce(.zero, +)
        return observedSeconds + DeltaT.prolepticStartingDTAI
    }
    
    private func getCurrentDTAI(date: AbsoluteDate) -> Duration {
        precondition(date >= leapSecondRange.begin)
        precondition(date <= leapSecondRange.end)
        
        let index: Int = leapSeconds.firstIndex { $0.absoluteDate > date } ?? leapSeconds.count
        let observedSeconds: Duration = leapSeconds[0 ..< index].map{ $0.duration }.reduce(.zero, +)
        return observedSeconds + .seconds(10)
    }
    
    private func getDUT1FromData(date: AbsoluteDate) -> (duration: Duration, source: DUT1Source) {
        precondition(date >= dUT1DataRange.begin)
        precondition(date <= dUT1DataRange.end)
        
        let seconds = date.timeIntervalSinceReferenceDate.timeComponents.seconds
        
        // Rows are equally spaced, so we can just compute the row number
        let firstRowTime: Int64 = parseDUT1Row(index: 0).time.timeComponents.seconds
        let secondRowTime: Int64 = parseDUT1Row(index: 1).time.timeComponents.seconds
        let rowIndex: Int64 = (seconds - firstRowTime) / (secondRowTime - firstRowTime)
        
        precondition(rowIndex >= 0 && rowIndex < dUT1CSV.rows.count)
        
        let row = parseDUT1Row(index: rowIndex)
        return (row.dUT1, row.source)
    }
    
    private func extrapolateDeltaT(date: AbsoluteDate) -> Duration {
        // If we don't have any data, use polynomial extrapolation
        let u = (getGregorianDateComponents(date: date).year! - 1820) / 100
        return .seconds(32 * u * u) - .seconds(20)
    }
}

extension DeltaT {
    // Proleptic leap seconds
    // Excerpted from Sauter (2025): https://www.systemeyescomputerstore.com/leap_seconds/proleptic_UTC.pdf
    //
    // Note: More accurate information on ΔT can be obtained from historic ΔT values at https://maia.usno.navy.mil/ser7/historic_deltat.data
    
    static let prolepticStartingDTAI: Duration = .seconds(-35)
    
    static let prolepticLeapSeconds: [LeapSecond] = [
        LeapSecond(setGregorianDate(1870, 1, 1, hour: 0), duration: .seconds(-1)), // DTAI = -30
        LeapSecond(setGregorianDate(1871, 1, 1, hour: 0), duration: .seconds(-1)),
        LeapSecond(setGregorianDate(1872, 1, 1, hour: 0), duration: .seconds(-1)),
        LeapSecond(setGregorianDate(1874, 1, 1, hour: 0), duration: .seconds(-1)),
        LeapSecond(setGregorianDate(1876, 1, 1, hour: 0), duration: .seconds(-1)),
        
        LeapSecond(setGregorianDate(1878, 7, 1, hour: 0), duration: .seconds(-1)), // DTAI = -35
        LeapSecond(setGregorianDate(1881, 1, 1, hour: 0), duration: .seconds(-1)),
        LeapSecond(setGregorianDate(1892, 7, 1, hour: 0), duration: .seconds(-1)), // DTAI = -37
        
        // The minimum value of ΔT was approximately January 1, 1893.
        // Note that prior leap seconds are usually negative, and later leap seconds are usually positive.
        
        LeapSecond(setGregorianDate(1897, 1, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1898, 7, 1, hour: 0), duration: .seconds(1)), // DTAI = -35
        LeapSecond(setGregorianDate(1899, 7, 1, hour: 0), duration: .seconds(1)),
        
        // The ephemeris second epoch is 1900 January 0 at 12 hours ephemeris time.
        // TT is the successor to ephemeris time.
        
        LeapSecond(setGregorianDate(1900, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1901, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1902, 1, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1902, 7, 1, hour: 0), duration: .seconds(1)), // DTAI = -30
        LeapSecond(setGregorianDate(1903, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1904, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1904, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1905, 7, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1906, 7, 1, hour: 0), duration: .seconds(1)), // DTAI = -25
        LeapSecond(setGregorianDate(1907, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1908, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1909, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1909, 7, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1910, 7, 1, hour: 0), duration: .seconds(1)), // DTAI = -20
        LeapSecond(setGregorianDate(1911, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1912, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1912, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1913, 7, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1914, 1, 1, hour: 0), duration: .seconds(1)), // DTAI = -15
        LeapSecond(setGregorianDate(1915, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1916, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1918, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1918, 7, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1920, 1, 1, hour: 0), duration: .seconds(1)), // DTAI = -10
        LeapSecond(setGregorianDate(1922, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1924, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1940, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1942, 7, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1944, 1, 1, hour: 0), duration: .seconds(1)), // DTAI = -5
        LeapSecond(setGregorianDate(1946, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1949, 1, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1951, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1955, 7, 1, hour: 0), duration: .seconds(1)),
        
        // International Atomic Time (TAI) was set equal to UT2 at 1 January 1958 0:00:00.
        // This established DTAI, as the accumulated ΔT since the ephemeris epoch was already about 32.18 seconds.
        // For continuity reasons, 1977 January 1.000 3725 (00:00:32.184) TT = 1977 January 1.000 0000 TAI
        
        LeapSecond(setGregorianDate(1957, 7, 1, hour: 0), duration: .seconds(1)),  // DTAI = 0
        LeapSecond(setGregorianDate(1959, 7, 1, hour: 0), duration: .seconds(1)),
        
        // When the Coordinated Universal Time (UTC) standard was instituted in 1960, based on atomic clocks,
        // it was felt necessary to maintain agreement with UT, which, until then, had been the reference for broadcast time services.
        // From 1960 to 1971, the rate of UTC atomic clocks was offset from a pure atomic time scale by the BIH to remain synchronized with UT2,
        // a practice known as the "rubber second".
        // The rate of UTC was decided at the start of each year, and was offset from the rate of atomic time:
        // * by −150 parts per 10^10 for 1960–1962,
        // * by −130 parts per 10^10 for 1962–63,
        // * by −150 parts per 10^10 again for 1964–65,
        // * and by −300 parts per 10^10 for 1966–1971.
        
        LeapSecond(setGregorianDate(1961, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1963, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1965, 1, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1966, 7, 1, hour: 0), duration: .seconds(1)), // DTAI = 5
        LeapSecond(setGregorianDate(1967, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1968, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1969, 7, 1, hour: 0), duration: .seconds(1)),
        LeapSecond(setGregorianDate(1970, 7, 1, hour: 0), duration: .seconds(1)),
        
        LeapSecond(setGregorianDate(1971, 7, 1, hour: 0), duration: .seconds(1)), // DTAI = 10
        
        // In 1972, the leap-second system was introduced so that the UTC seconds could be set exactly equal to the standard SI second,
        // while still maintaining the UTC time of day and changes of UTC date synchronized with those of UT1.
        // By then, the UTC clock was already 10 seconds behind TAI, which had been synchronized with UT1 in 1958,
        // but had been counting true SI seconds since then.
    ]
}
