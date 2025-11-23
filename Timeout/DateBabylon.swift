// Swift port of DateBabylon.ts

import Foundation

let one_day: TimeInterval = 86400

extension Bool {
    var intValue: Int {
        return self ? 1 : 0
    }
}

extension Date {
    func getUTCDate() -> Int {
        getUTCCalendar().component(.day, from: self)
    }
    
    func getUTCMonth() -> Int {
        getUTCCalendar().component(.month, from: self) - 1
    }
    
    func getUTCFullYear() -> Int {
        let era = getUTCCalendar().component(.era, from: self)
        let year = getUTCCalendar().component(.year, from: self)
        return era == 1 ? year : -year + 1
    }
    
    func valueOf() -> TimeInterval {
        self.timeIntervalSince1970
    }
}

func mod(_ n: Int, _ m: Int) -> Int {
    return ((n % m) + m) % m
}

func clamp(_ number: Int, _ minVal: Int, _ maxVal: Int) -> Int {
    return max(minVal, min(number, maxVal))
}

func setDate(_ year: Int, _ month: Int, _ day: Int, _ offset: Int = 0) -> Date {
    let calendar = getUTCCalendar()
    let components = DateComponents(year: year, month: month, day: day, hour: 12, minute: 0, second: offset)
    return calendar.date(from: components)!
}

func getEpactEAS(_ y: Int) -> (Int, Int) {
    let year = Double(y)
    let goldenNumber: Int = mod(Int(year), 19) + 1
  
    let epactShift: Int = (Int(year) - 1582) * 11
    let saltusLunae: Int = Int(floor((year - 1596)/19) + 1)
    
    let _solar0: Int = Int(floor(year / 100) - 15)
    let _solar1: Int = Int(floor(year / 400) - 3)
    let solarEq: Int = -1 * _solar0 + _solar1
    let lunarEq: Int = Int(floor((year - 1800)/2500) + 1 +
        floor((year - 2100)/2500) + 1 +
        floor((year - 2400)/2500) + 1 +
        floor((year - 2700)/2500) + 1 +
        floor((year - 3000)/2500) + 1 +
        floor((year - 3300)/2500) + 1 +
        floor((year - 3600)/2500) + 1 +
        floor((year - 3900)/2500) + 1)
  
    let epact: Int = mod(26 + epactShift + saltusLunae + solarEq + lunarEq, 30)
    let special: Int = (epact == 25 && goldenNumber > 11) ? 1 : 0
    
    return (epact, special)
}

func isLongBABNoisy(_ y: Int) -> Int {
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

func isLongBAB(_ y: Int) -> Bool {
    let R = isLongBABNoisy(y)
    let lengthList = [true, false, false, true, false, false, true, false, true, false, false, true, false, false, true, false, false, true, false, false, false, true]
    return lengthList[R]
}

func isLongEAS(_ year: Int) -> Int {
    let epact = getEpactEAS(year)
    let epactN = getEpactEAS(year + 1)

    let cond1: Bool = !(0 < epact.0 && epact.0 < 20)
    let cond2: Bool = (epact.0 == 19 && epactN.0 == 1)
    let cond3: Bool = (epact.0 == 18 && epactN.0 == 1)
    let cond4: Bool = (epact.0 == 20 && epactN.0 == 0)
  
    return (cond1.intValue + cond2.intValue + cond3.intValue - cond4.intValue)
}

func getNewMoonsEASStop(_ year: Int, _ stop: Bool = false, _ stop2: Bool = false) -> [Date] {
    
    let epact = getEpactEAS(year)
    let epactN = getEpactEAS(year + 1)
    let offset = Int(one_day) * (mod(31 - epact.0, 30) +
                                 (mod(31 - epact.0, 30) == 0 ? 30 : 0) - 1)
    let hollow = Int(one_day) * (((epact.0 != 0) && (epact.0 < (25 - epact.1)) ? -1 : 0) - epact.1)

    var moons = [setDate(year, 1, 1, offset),       // january
          setDate(year, 1, 31, offset + hollow),    // february
          setDate(year, 3, 1, offset),              // march
          setDate(year, 3, 31, offset + hollow),    // april
          setDate(year, 4, 29, offset),             // may
          setDate(year, 5, 29, offset + hollow),    // june
          setDate(year, 6, 27, offset),             // july
          setDate(year, 7, 27, offset + hollow),    // august
          setDate(year, 8, 25, offset),             // september
          setDate(year, 9, 24, offset + hollow),    // october
          setDate(year, 10, 23, offset),            // november
          setDate(year, 11, 22, offset + hollow),   // december
          setDate(year, 12, 21, offset)             // undecember
        ]

    // remove next year moons
    if (moons.last!.getUTCMonth() == 0) {
        moons.removeLast()
    }

    if (epact.0 == 19 && epactN.0 == 1) {
        moons.append(setDate(year, 12, 31))
    }
    if (epact.0 == 18 && epactN.0 == 1) {
        moons.append(setDate(year+1, 1, 1))
    }
    if (epact.0 == 20 && epactN.0 == 0) {
        moons.removeLast()
    }

    let cond1 : Bool = isLongBAB(year-1)
    let cond2 : Bool = (isLongBABNoisy(year-1) == 20 || isLongBABNoisy(year-1) == 21)

    let startMonth = min(0, (cond1.intValue - cond2.intValue) - isLongEAS(year-1)) + 4
    
    guard stop == false else {
        return Array(moons[0 ..< startMonth])
    }

    moons = Array(moons[(startMonth - 1)...])
    moons = moons + getNewMoonsEASStop(year+1, true)
    
    guard stop2 == false else {
        return moons
    }
    
    // Call getNewMoonsEAS(_ year: Int) in case of fallthrough
    abort()
}

func getNewMoonsEAS(_ year: Int) -> [TimeInterval] {
    
    var moons : [Date] = getNewMoonsEASStop(year, false, true)
    
    for i in 1 ..< moons.count - 1 {
        if ((moons[i].valueOf() - moons[i-1].valueOf()) / one_day == 29 &&
            (moons[i+1].valueOf() - moons[i].valueOf()) / one_day == 31) {
            moons[i] = setDate(moons[i].getUTCFullYear(), moons[i].getUTCMonth() + 1, moons[i].getUTCDate(), Int(one_day))
        }
    }
  
    moons.removeLast() // last moon needed for 31-fixing is now unnecessary

    var moonDays: [TimeInterval] = []
    for i in 0 ..< moons.count {
        moonDays.append((moons[i].valueOf() - moons[0].valueOf()) / one_day)
    }

    moonDays.append(999)

    return moonDays // [TimeInterval]
    
}

func calcDateEAS(_ date: Date) -> (Int, Int, String, String, Int, Int) {
    var year = date.getUTCFullYear()

    let today = floor(date.valueOf() / one_day)

    var monthDays = getNewMoonsEAS(year)
    var dayYear = today - floor(getNewMoonsEASStop(year, false, true)[0].valueOf() / one_day)

    if (dayYear < 0) {
        year -= 1
        monthDays = getNewMoonsEAS(year)
        dayYear = today - floor(getNewMoonsEASStop(year, false, true)[0].valueOf() / one_day)
    }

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

    if (isLongBABNoisy(year) != 17) {
        monthNameB = ["Nīsannu", "Ayyāru", "Sīmannu", "Du'ūzu", "Ābu", "Ulūlū", "Tašrītu", "Araḫsamna", "Kislīmu", "Ṭebētu", "Šabāṭu", "Addāru", "Addāru Arku"]
        monthNameS = ["Parazaŋar", "Gusisa", "Šegušubaŋar", "Šunuŋun", "Neiziŋar", "Kiŋ-Innanak", "Dukug", "Apintuḫa", "Gangane", "Abe", "Udduru", "Šekinkud", "Dirišekinkud"]
    } else {
        monthNameB = ["Nīsannu", "Ayyāru", "Sīmannu", "Du'ūzu", "Ābu", "Ulūlū", "Ulūlū Arku", "Tašrītu", "Araḫsamna", "Kislīmu", "Ṭebētu", "Šabāṭu", "Addāru"]
        monthNameS = ["Parazaŋar", "Gusisa", "Šegušubaŋar", "Šunuŋun", "Neiziŋar", "Kiŋ-Innanak", "Diri-Kiŋ-Innanak", "Dukug", "Apintuḫa", "Gangane", "Abe", "Udduru", "Šekinkud"]
    }

    return (Int(day), Int(month + 1), monthNameB[month], monthNameS[month], year + 747, year + 311)
}
