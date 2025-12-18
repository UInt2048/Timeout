//
//  DateMars.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation
import BigNum

// Constants from equation C-2 at https://www.giss.nasa.gov/tools/mars24/help/algorithm.html
let solDayRatio: DurationRational = durationRational(10_274_912_517, 10_000_000_000)
let k: DurationRational = durationRational(9626, 10_000_000)

// Note: The "seconds" here are Mars seconds, not SI seconds!
func getMarsSolDateMarsSeconds(date: any AbsoluteDateProtocol) -> BigDuration {
    // Equation from Allison and McEwen (2000), p. 227: https://www.giss.nasa.gov/pubs/docs/2000/2000_Allison_al05000n.pdf
    // As defined, consistent with the terrestrial convention for Mean Solar Time,
    // JD 2451549.5 (2000 January 06 00:00:00) corresponds to a near coincidence of the terrestrial Greenwich mean solar midnight and the Martian mean solar (prime meridian) midnight.
    // The addition of the integer number 44796 assures a positive result for the indicated fractional part in (22) for any date since JD 2405522 (1873 December 29.5).
    let JDShift: BigDuration = .seconds(Int64(4_453_833_600)) // 86400 * 51549
    let JD: BigDuration = getMJDDuration(date) - JDShift
    let JDSol: BigDuration = JD / solDayRatio
    
    let startShift: BigDuration = .seconds(Int64(3_870_374_400)) // 86400 * 44796.0
    let mapErrorCorrection: BigDuration = .seconds(Int64(83)) + .microseconds(Int64(168_640)) // 86400 * k
    let zeroPoint = startShift - mapErrorCorrection
    
    return JDSol + zeroPoint
}

func getMarsSecondsDateComponents(date: any AbsoluteDateProtocol) -> DateComponents {
    let msd = getMarsSolDateMarsSeconds(date: date)
    
    let (seconds, _) = msd.timeComponents
    let (nanoseconds, _) = msd.timeNanoseconds
    
    let result = multiplediv(seconds, [86400, 3600, 60, 1])
    let (sol, hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]), Int(result[3]))
    
    return DateComponents(day: sol,
                          hour: hour, minute: minute, second: second,
                          nanosecond: Int(nanoseconds),
                          weekday: mod(Int(sol) + 1, 7) + 1)
}

// Returned in SI seconds
func getMarsSolDateInterval(date: any AbsoluteDateProtocol) -> BigDuration {
    // Equation from Allison and McEwen (2000), p. 227: https://www.giss.nasa.gov/pubs/docs/2000/2000_Allison_al05000n.pdf
    // As defined, consistent with the terrestrial convention for Mean Solar Time,
    // JD 2451549.5 (2000 January 06 00:00:00) corresponds to a near coincidence of the terrestrial Greenwich mean solar midnight and the Martian mean solar (prime meridian) midnight.
    // The addition of the integer number 44796 assures a positive result for the indicated fractional part in (22) for any date since JD 2405522 (1873 December 29.5).
    let JDShift: BigDuration = .seconds(Int64(4_453_833_600)) // 86400 * 51549
    let JD: BigDuration = getMJDDuration(date) - JDShift
    let zeroSI = BigDuration(seconds: 3_976_775_751, attoseconds: 348_586_464_213_312_000) // solDayRatio * 86400 * (44796.0 - k)
    return JD + zeroSI
}

func getMarsDateComponents(date: any AbsoluteDateProtocol) -> DateComponents {
    let solDate = getMarsSolDateInterval(date: date)
    
    let divisor = solDayRatio * 86400
    let division = solDate.exactTimeInterval / divisor
    let (sol, r) = division.asMixedCorrected
    let remainingTime = BigDuration(seconds: r * divisor)
    
    // Now compute the remaining time found
    let (seconds, _) = remainingTime.timeComponents
    let (nanoseconds, _) = remainingTime.timeNanoseconds
    
    let result = multiplediv(seconds, [3600, 60, 1])
    let (hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]))
    
    return DateComponents(day: Int(sol),
                          hour: hour, minute: minute, second: second,
                          nanosecond: Int(nanoseconds),
                          weekday: mod(Int(sol) + 1, 7) + 1)
}
