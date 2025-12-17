print("Hello world!")

let cf1: CFAbsoluteDate = gregorianCF(2016, 12, 31, hour: 23, minute: 59, second: 59, nanosecond: 0)
let cf2: CFAbsoluteDate = gregorianCF(2017, 1, 1, .seconds(1), hour: 0, minute: 0, second: 0, nanosecond: 0)
let cf3: CFAbsoluteDate = gregorianCF(2017, 1, 1, hour: 0, minute: 0, second: 0, nanosecond: 0)

let tai1 = TAIAbsoluteDate(absoluteCF: cf1)
let tai2 = TAIAbsoluteDate(absoluteCF: cf2)
let tai3 = TAIAbsoluteDate(absoluteCF: cf3)

precondition(cf1 == CFAbsoluteDate(absoluteTAI: tai1))
precondition(cf2 == CFAbsoluteDate(absoluteTAI: tai2))
precondition(cf3 == CFAbsoluteDate(absoluteTAI: tai3))

let cf4: CFAbsoluteDate = julianCF(2016, 10, 19, .seconds(1), hour: 0, minute: 0, second: 0, nanosecond: 0)
precondition(cf2 == cf4)

let comp2 = getGregorianDateComponents(cf2)

let tai5: TAIAbsoluteDate = gregorianTAI(2017, 1, 1, hour: 0, minute: 0, second: 36)
precondition(tai2 == tai5)

print(DeltaT.global.leapSecondRange)
print(DeltaT.global.getDTAI(date: nowCF))

let nowCF = CFAbsoluteDate.unsafeNow()
let nowTAI = TAIAbsoluteDate.unsafeNow()

let posixStart = CFAbsoluteDate.posixNonLeap(.seconds(0))
print(DeltaT.global.getDTAI(date: posixStart))
print(nowCF - posixStart)
print(nowCF -! posixStart)

import Foundation
Timeout.getComponents(nowCF, componentsSource: .earth, identifier: Calendar.Identifier.iso8601)
Timeout.getComponents(nowCF, componentsSource: .earth, identifier: nil)
