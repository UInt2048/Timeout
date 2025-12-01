//
//  DateMars.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/29.
//

import Foundation

// Constants from equation C-2 at https://www.giss.nasa.gov/tools/mars24/help/algorithm.html
let solDayRatio: Double = 1.0274912517
let k: Double = 0.0009626

func closeMult(_ d: Duration, _ r: Double) -> Duration {
    /*
    let x: Int = Double.significandBitCount - 1
    var significand: UInt64 = r.significandBitPattern
    var result = d
    for i in x ... 0 {
        let s = (significand / (1 << i)) != 0
        let j = (x - i) + 1
        if s {
            result += result / Int64(1 << Int64(j))
            significand -= (1 << i)
        }
    }
    
    let exponent = r.exponent
    if exponent < 0 {
        return result / (1 << -exponent)
    }
    return result * (1 << exponent)
     */
    let (d_sec, d_atto) = d.timeComponents
    let s = Double(d_sec) * r
    let a = Double(d_atto) * r
    let (s1, r1) = floatdiv(s, 1.0)
    let seconds = s1
    let attoseconds = 1e18 * r1 + a
    return Duration(secondsComponent: Int64(seconds), attosecondsComponent: Int64(attoseconds))
}

// Note: The "seconds" here are Mars seconds, not SI seconds!
func getMarsSolDateMarsSeconds(date: AbsoluteDate) -> Duration {
    // Equation from Allison and McEwen (2000), p. 227: https://www.giss.nasa.gov/pubs/docs/2000/2000_Allison_al05000n.pdf
    // As defined, consistent with the terrestrial convention for Mean Solar Time,
    // JD 2451549.5 (2000 January 06 00:00:00) corresponds to a near coincidence of the terrestrial Greenwich mean solar midnight and the Martian mean solar (prime meridian) midnight.
    // The addition of the integer number 44796 assures a positive result for the indicated fractional part in (22) for any date since JD 2405522 (1873 December 29.5).
    let JDShift: Duration = .seconds(Int64(211813876800)) // 86400 * 2451549.5
    let JD: Duration = getJulianDayNumberInterval(date: date) - JDShift
    let JDSol: Duration = closeMult(JD, 1 / solDayRatio)
    
    let startShift: Duration = .seconds(Int64(3870374400)) // 86400 * 44796.0
    let mapErrorCorrection: Duration = .seconds(Int64(83)) + .microseconds(Int64(168640)) // 86400 * k
    let zeroPoint = startShift - mapErrorCorrection
    
    return JDSol + zeroPoint
}

func getMarsSecondsDateComponents(date: AbsoluteDate) -> DateComponents {
    let msd = getMarsSolDateMarsSeconds(date: date)
    
    let (seconds, attoseconds) = msd.timeComponents
    let result = multiplediv(seconds, [Int64(one_day), 3600, 60, 1])
    let (sol, hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]), Int(result[3]))
    
    return DateComponents(day: sol,
                          hour: hour, minute: minute, second: second,
                          nanosecond: Int(attoseconds / 1_000_000_000),
                          weekday: mod(Int(sol) + 1, 7) + 1)
}

// Returned in SI seconds
func getMarsSolDateInterval(date: AbsoluteDate) -> Duration {
    // Equation from Allison and McEwen (2000), p. 227: https://www.giss.nasa.gov/pubs/docs/2000/2000_Allison_al05000n.pdf
    // As defined, consistent with the terrestrial convention for Mean Solar Time,
    // JD 2451549.5 (2000 January 06 00:00:00) corresponds to a near coincidence of the terrestrial Greenwich mean solar midnight and the Martian mean solar (prime meridian) midnight.
    // The addition of the integer number 44796 assures a positive result for the indicated fractional part in (22) for any date since JD 2405522 (1873 December 29.5).
    let JDShift: Duration = .seconds(Int64(211_813_876_800)) // 86400 * 2451549.5
    let JD: Duration = getJulianDayNumberInterval(date: date) - JDShift
    let zeroSI = Duration(secondsComponent: 3_976_775_751, attosecondsComponent: 348_586_464_213_312_000) // solDayRatio * 86400 * (44796.0 - k)
    return JD + zeroSI
}

func getMarsDateComponents(date: AbsoluteDate) -> DateComponents {
    let exact = getMarsSolDateInterval(date: date)
    
    // Divide the number of sols out using the inexact Mars components
    var sol = getMarsSecondsDateComponents(date: date).day!
    var midnight = closeMult(.seconds(sol) * 86400, solDayRatio)
    var remainingTime = exact - midnight
    
    // Due to imprecision, we might get a negative remainder
    if remainingTime < .zero {
        sol -= 1
        midnight = closeMult(.seconds(sol) * 86400, solDayRatio)
        remainingTime = exact - midnight
    }
    
    // Now compute the remaining time found
    let (seconds, attoseconds) = remainingTime.timeComponents
    let result = multiplediv(seconds, [3600, 60, 1])
    let (hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]))
    
    return DateComponents(day: sol,
                          hour: hour, minute: minute, second: second,
                          nanosecond: Int(attoseconds / 1_000_000_000),
                          weekday: mod(Int(sol) + 1, 7) + 1)
}
