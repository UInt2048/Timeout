// Swift port of DateBabylon.ts

import Foundation

let one_day: TimeInterval = 86400

fileprivate extension AbsoluteDate {
    func getGregorianDay() -> Int {
        getGregorianDateComponents(date: self).day!
    }
    
    func getGregorianMonth() -> Int {
        getGregorianDateComponents(date: self).month!
    }

    func getDays() -> Int64 {
        self.timeIntervalSinceReferenceDate.components.seconds / 86400
    }
}

// See Roegel (2014): https://members.loria.fr/Roegel/loc/epact19.pdf
// The epact of the year is the age of the moon on Jan. 1st, minus 1 (mod. 30). (p. 2)
// Calculated by the conditions of page 5:
func getEpactComputus(_ y: Int) -> (epact: Int, special: Int) {
    let year = Double(y)
    let goldenNumber: Int = mod(Int(year), 19) + 1
  
    // 1. In the latter part of the year 1582, the epact was set to 26
    // 2. The epact of a new year is obtained by adding 11 to the epact of the preceding year
    let epactShift: Int = (Int(year) - 1582) * 11 + 26
    
    // After 19 years, the epact must be corrected by one day for the cycle to repeat. This is the so-called saltus lunae ("leap of the moon").
    // 3. by adding 1 if the golden number of the new year is 1 (this is the case in 1596 and then every 19 years)
    let saltusLunae: Int = Int(floor((year - 1596) / 19) + 1)
    
    // 4. by removing 1 if the new year is a century year but not a leap year (such as 1700, 1800, 1900, 2100, etc.)
    let solar0: Int = Int(floor(year / 100) - 15) // set to zero in 16th century: remove 100, 200, 300, ..., 1500
    let solar1: Int = Int(floor(year / 400) - 3) // set to zero in 16th century: remove 400, 800, 1200
    let solarEq: Int = solar1 - solar0
    
    // 5. and by adding 1 if the new year (modulo 2500) is 1800, 2100, 2400, 2700, 3000, 3300, 3600 or 3900
    let lunarEq: Int = Int(floor((year - 1800) / 2500) + 1 +
        floor((year - 2100) / 2500) + 1 +
        floor((year - 2400) / 2500) + 1 +
        floor((year - 2700) / 2500) + 1 +
        floor((year - 3000) / 2500) + 1 +
        floor((year - 3300) / 2500) + 1 +
        floor((year - 3600) / 2500) + 1 +
        floor((year - 3900) / 2500) + 1)
  
    // 6. finally, the remainder of the value obtained divided by 30 ...
    let epact: Int = mod(epactShift + saltusLunae + solarEq + lunarEq, 30)
    // ...except for ... 25 which is kept 25 when the golden number is greater than 11
    let special: Int = (epact == 25 && goldenNumber > 11) ? 1 : 0
    
    return (epact, special)
}

/*
 Adjust the 19-year cycle to be slightly more accurate
 Metonic cycle:
 687 tropical years = 250921.39 days;
 8497 lunations = 250921.41 days;
 */
func getBabylonCyclePosition(_ y: Int) -> Int {
    let year = y - 1751
    var R = mod(year, 687)
    
    switch (R) {
    case 684:
        R = 19
        //fallthrough // TODO: Was this intentional?
    case 685:
        R = 20
    case 686:
        R = 21
    default:
        R = mod(R, 19)
    }
    
    return R
}

func isBabylonIntercalationYear(_ y: Int) -> Bool {
    let R = getBabylonCyclePosition(y)

    /*
     See Assar (2003): https://www.jstor.org/stable/4300642
     The expected fourth cycle commened on 1 Nisanu 503 B.C., the nineteenth year of Darius I (522-486 B.C.).
     This date inaugurates the widely attested Babylonian nineteen-year intercalary cycle
     whose original discovery and application have been incorrecly but habitually attributed
     to the great Greek astronomer Meton who, on 27 June 432 B.C., introduced a similar scheme at Athens for astronomical purposes.
     The improved Babylonian method stipulated seven intercalations every nineteen years
     beginning with a VI₂ [Ululu II] in year 1 and a XII₂ [Adaru II] in years 3, 6, 9, 11, 14, and 17.
     */
    
    // Equivalently, if Ululu II is year 17, Adaru II is in years 0, 3, 6, 8, 11, and 14.
    let lengthList = [
        true, false, false, // 0, 1, 2
        true, false, false, // 3, 4, 5
        true, false, // 6, 7
        true, false, false, // 8, 9, 10
        true, false, false, // 11, 12, 13
        true, false, false, // 14, 15, 16
        true, false, // 17 (Ululu II), 18
        false, false, true // slight corrections for long-term accuracy
    ]
    return lengthList[R]
}

// Internal method for getNewMoonComputusDayOfYear(_ year: Int, stop: EASStop)
func handleSpecialCasesComputus(_ year: Int) -> Int {
    let (epact, _) = getEpactComputus(year)
    let (epactN, _) = getEpactComputus(year + 1)

    let longEpactCondition: Bool = !(0 < epact && epact < 20)
    /* There are for instance years where the epact is 19,
    and the epact gap to the next year is 12, but without the golden number being
    19. Such a year is the year 16399, which has a golden number of 3, and which
    leads to the year 16400 with an epact of 1 (p. 7) */
    let epact19SpecialCase: Bool = (epact == 19 && epactN == 1)
    // In this first case, a problem also occurs when the epact goes from 18 to 1. (p. 7)
    let epact18SpecialCase: Bool = (epact == 18 && epactN == 1)
    // A symmetrical problem occurs when the epact goes from 20 to 0. (p. 8)
    let epact20SpecialCase: Bool = (epact == 20 && epactN == 0)
  
    return (longEpactCondition.intValue + epact19SpecialCase.intValue + epact18SpecialCase.intValue - epact20SpecialCase.intValue)
}

fileprivate func babylonSpecialAbsoluteDate(_ year: Int, _ month: Int, _ day: Int, offsetDays: Int = 0) -> AbsoluteDate {
    setGregorianDate(Int64(year), Int64(month), Int64(day), hour: 12) + .seconds(86400 * offsetDays)
}

// Use the computus calculation to determine new moons from the Gregorian calendar
private func getNewMoonComputusDatesInternal(year: Int, stopEarly: Bool) -> [AbsoluteDate] {
    let (epact, special) = getEpactComputus(year)
    let (epactN, _) = getEpactComputus(year + 1)
    let offset = (mod(31 - epact, 30) + (mod(31 - epact, 30) == 0 ? 30 : 0) - 1)
    let hollow = (((epact != 0) && (epact < (25 - special)) ? -1 : 0) - special)

    var moons = [babylonSpecialAbsoluteDate(year, 1, 1, offsetDays: offset),       // january
          babylonSpecialAbsoluteDate(year, 1, 31, offsetDays: offset + hollow),    // february
          babylonSpecialAbsoluteDate(year, 3, 1, offsetDays: offset),              // march
          babylonSpecialAbsoluteDate(year, 3, 31, offsetDays: offset + hollow),    // april
          babylonSpecialAbsoluteDate(year, 4, 29, offsetDays: offset),             // may
          babylonSpecialAbsoluteDate(year, 5, 29, offsetDays: offset + hollow),    // june
          babylonSpecialAbsoluteDate(year, 6, 27, offsetDays: offset),             // july
          babylonSpecialAbsoluteDate(year, 7, 27, offsetDays: offset + hollow),    // august
          babylonSpecialAbsoluteDate(year, 8, 25, offsetDays: offset),             // september
          babylonSpecialAbsoluteDate(year, 9, 24, offsetDays: offset + hollow),    // october
          babylonSpecialAbsoluteDate(year, 10, 23, offsetDays: offset),            // november
          babylonSpecialAbsoluteDate(year, 11, 22, offsetDays: offset + hollow),   // december
          babylonSpecialAbsoluteDate(year, 12, 21, offsetDays: offset)             // undecember
        ]

    // remove next year moons
    if (moons.last!.getGregorianMonth() == 1) {
        moons.removeLast()
    }

    // Address exceptions described above on pp. 7-8
    // Hence, the Compendium rule forgets to add a new moon between December 2, 16399 and January 30, 1640. (p. 7)
    if (epact == 19 && epactN == 1) {
        moons.append(babylonSpecialAbsoluteDate(year, 12, 31))
    }
    // A new moon should therefore be added on January 1st of the second year, creating two months of 29 days. (p. 8)
    if (epact == 18 && epactN == 1) {
        moons.append(babylonSpecialAbsoluteDate(year + 1, 1, 1))
    }
    // Either the new moon on December 31st or the new moon of January 1st must be removed. (p. 8)
    if (epact == 20 && epactN == 0) {
        moons.removeLast()
    }

    let isLastYearIntercalation : Bool = isBabylonIntercalationYear(year - 1)
    let isBabylonCycleAdjusted : Bool = (getBabylonCyclePosition(year - 1) == 20 || getBabylonCyclePosition(year - 1) == 21)

    let startMonth = min(0, (isLastYearIntercalation.intValue -
                             isBabylonCycleAdjusted.intValue) -
                         handleSpecialCasesComputus(year - 1)) + 4
    
    guard !stopEarly else {
        return Array(moons[0 ..< startMonth])
    }
    
    moons = Array(moons[(startMonth - 1)...])
    moons = moons + getNewMoonComputusDatesInternal(year: year + 1, stopEarly: true)
    return moons
}

func getNewMoonComputusDates(_ year: Int) -> [AbsoluteDate] {
    getNewMoonComputusDatesInternal(year: year, stopEarly: false)
}

// Return new moons in day of year units
func getNewMoonComputusDayOfYear(_ year: Int) -> [Int64] {
    var moons: [AbsoluteDate] = getNewMoonComputusDates(year)
    
    for i in 1 ..< moons.count - 1 {
        if ((moons[i].getDays() - moons[i - 1].getDays()) == 29 &&
            (moons[i + 1].getDays() - moons[i].getDays()) == 31) {
            moons[i] = babylonSpecialAbsoluteDate(moons[i].getGregorianYear(), moons[i].getGregorianMonth(), moons[i].getGregorianDay(), offsetDays: 1)
        }
    }
  
    moons.removeLast() // last moon needed for 31-fixing is now unnecessary

    var moonDays: [Int64] = []
    for i in 0 ..< moons.count {
        moonDays.append(moons[i].getDays() - moons[0].getDays())
    }

    moonDays.append(999)

    return moonDays
}

func babylonTupleInternal(_ date: AbsoluteDate) -> (Int, Int, String, String, Int, Int) {
    var year = date.getGregorianYear()

    let today = date.getDays()
    
    // Get new moons from Gregorian calendar with Easter computus calculation

    var monthDays = getNewMoonComputusDayOfYear(year)
    var dayYear = today - getNewMoonComputusDates(year).first!.getDays()

    if (dayYear < 0) {
        year -= 1
        monthDays = getNewMoonComputusDayOfYear(year)
        dayYear = today - getNewMoonComputusDates(year).first!.getDays()
    }
    
    // Use lunar information to compute the calendar

    var month = 0

    if (dayYear >= 0) {
        while (true) {
            if (dayYear >= monthDays[month] && dayYear < monthDays[month + 1]) {
                break
            }
            month += 1
        }
    }

    let day = dayYear - monthDays[month] + 1

    var monthNameB, monthNameS : [String]

    // In the cycle of 19 years, the month Addaru 2 was intercalated,
    // except in the year that was number 17 in the cycle, when the month Ulūlu 2 was inserted instead
    if (getBabylonCyclePosition(year) != 17) {
        monthNameB = ["Nīsannu", "Ayyāru", "Sīmannu", "Du'ūzu", "Ābu", "Ulūlū", "Tašrītu", "Araḫsamna", "Kislīmu", "Ṭebētu", "Šabāṭu", "Addāru", "Addāru Arku"]
        monthNameS = ["Parazaŋar", "Gusisa", "Šegušubaŋar", "Šunuŋun", "Neiziŋar", "Kiŋ-Innanak", "Dukug", "Apintuḫa", "Gangane", "Abe", "Udduru", "Šekinkud", "Dirišekinkud"]
    } else {
        monthNameB = ["Nīsannu", "Ayyāru", "Sīmannu", "Du'ūzu", "Ābu", "Ulūlū", "Ulūlū Arku", "Tašrītu", "Araḫsamna", "Kislīmu", "Ṭebētu", "Šabāṭu", "Addāru"]
        monthNameS = ["Parazaŋar", "Gusisa", "Šegušubaŋar", "Šunuŋun", "Neiziŋar", "Kiŋ-Innanak", "Diri-Kiŋ-Innanak", "Dukug", "Apintuḫa", "Gangane", "Abe", "Udduru", "Šekinkud"]
    }

    /*
     See Assar (2003): https://www.jstor.org/stable/4300642
     The alignment of these four months renders the assimilation of the two systems complete and proves that the Macedonians had unambiguously adopted the Babylonian intercalary scheme prior to 323 B.C.
     However, there remained a minor but notable difference between the two calendars.
     While the Babylonian began the year with 1 Nisanu in the spring, the Macedonian started six months earlier with 1 Dios in autumn.
     This meant that the first six Babylonian months had the same year number as those in the second half of the Macedonian year while the ones in the second half of the Babylonian remained one year behind those in the first half of the Macedonian calendar.
     ...
     Shortly after, in 311 B.C., he [King Seleucus] began enumerating his satrapal years in Babylon. This point later became the antedated epoch of the Seleucid era according to the Babylonian reckoning (SEB).
     ...
     After assuming the royal title in 305/4 B.C., Selucus I backdated his first regnal year to 1 Nisanu 311 B.C. on the Babylonian calendar. At the same time, he employed the Macednonian reckoning and pushed his accession year to 1 Dios 312 B.C. (owing to the difference between the Macedonian and Babylonian beginnings of the calendar year). This began the antedated epoch of the Seleucid Era according to the Macedonian calendar (SEM).
     */
    // We will provide the Seleucid era Babylonian reckoning (obviously),
    // and an arbitrary convention starting from King Nabû-nāṣir's regnal years for convenience
    return (Int(day), Int(month + 1), monthNameB[month], monthNameS[month], year + 747, year + 311)
}
