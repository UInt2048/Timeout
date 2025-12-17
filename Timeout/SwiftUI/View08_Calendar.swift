//
//  CalendarView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var view08: some View {
        // Chinese calendar
        // Epoch reason: 2637 BC starts a 60-year cycle
        // presumed to have contained the Yellow Emperor's reign
        
        /*Text("01 First Month [1], 1 1 = 15 February, -2636\n" +
             "01 First Month [1], 1 78 = 2 February, 1984")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Chinese calendar",
                subtitle: epochString(date: julianCF(1983, 11, 20, .zero),
                                      generator: calendarGenerator(identifier: .chinese)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.chinese)
        
        // Indian national calendar
        // Epoch reason: Rule of king Chashtana in 78 CE

        /*Text("01 Chaitra [1], 0 Saka = 22 March, 78")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Indian national calendar",
                subtitle: epochString(date: julianCF(78, 1, 24, .zero),
                                      generator: calendarGenerator(identifier: .indian)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.indian)
        
        // Islamic calendar
        // Epoch reason: Hijrah (Muhammad's journey from Mecca to Medina)
        // according to Umar ibn Al-Khattab in 638 AD
        
        /*Text("01 Muharram [1], 1 AH = 18 July, 622")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Indian national calendar",
                subtitle: epochString(date: julianCF(622, 5, 15, .zero),
                                      generator: calendarGenerator(identifier: .islamic)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.islamic)
        
        // Iranian Solar Hijri calendar
        // Epoch reason: Hijrah, but counts solar years instead of lunar years
        
        /*Text("01 Farvardin [1], 1 AP = 21 March, 622")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Iranian Solar Hijri calendar",
                subtitle: epochString(date: julianCF(622, 1, 18, .zero),
                                      generator: calendarGenerator(identifier: .persian)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.persian)
    }
}

extension MainView {
    @ViewBuilder
    var view09: some View {
        // Julian calendar
        // Note: Inconsistent leap years in early adoption not accounted for
        // Epoch reason: Jesus' incarnation according to Dionysius in 525 AD
        
        /*Text("01 Martius [1], 1 AD = 27 February, 1")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Julian calendar",
                subtitle: epochString(date: julianCF(1, 1, 1, .zero),
                                      generator: getJulianTuple),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: "julian")

        // Ethiopic calendar
        // Annunciation of the Incarnation of Jesus on 25 March AD 9 (Julian),
        // as calculated by Annianus of Alexandria c. 400
        
        /*Text("01 Meskerem [1], 1 Amete Mihret = 27 August, 8")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Ethiopic calendar",
                subtitle: epochString(date: julianCF(8, 6, 29, .zero),
                                      generator: calendarGenerator(identifier: .ethiopicAmeteMihret)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.ethiopicAmeteMihret)
        
        // Thai Buddhist calendar
        // Epoch reason: Death of Siddhartha Gautama
        // according to Thai Buddhist tradition is 11 March 544 BCE
        
        /*Text("15 October [10], 2125 BE = 15 October, 1582")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Thai Buddhist calendar",
                subtitle: epochString(date: julianCF(1582, 8, 5, .zero),
                                      generator: calendarGenerator(identifier: .buddhist)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.buddhist)
        
        // Baha'i calendar
        // Tabular adjustment provided for 2015 ..< 2065
        // NOTE: We assume the year starts on 20 March from then on
        // Epoch reason: 1844 AD is the year the Bab started his ministry
        
        /*Text("01 Bahá [1], 1 BE = 21 March, 1844")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Baha'i calendar",
                subtitle: epochString(date: julianCF(1844, 1, 9, .zero),
                                      generator: getBahaiTuple),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: "bahai")
    }
}

extension MainView {
    @ViewBuilder
    var view10: some View {
        // Mayan long count calendar
        // Epoch reason: Creation according to Maya
        
        /*Text("00.00.00.00.00.00 = 11 August, 3114 BC")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Mayan Long Count calendar",
                subtitle: epochString(date: julianCF(-3113, 7, 6, .zero),
                                      generator: getMayanTuple),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: "mayan")
        
        // Hebrew calendar
        // Epoch reason: Creation of the world according to Maimonides in 1178 AD
        
        /*Text("01 Tishri [1], 1 AM = 7 September, -3760")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Hebrew calendar",
                subtitle: epochString(date: julianCF(-3760, 8, 7, .zero),
                                      generator: calendarGenerator(identifier: .hebrew)),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: Calendar.Identifier.hebrew)
        
        // The next two calendars are the same,
        // except for month names and their epoch
        // Note: This is a rules-based approximation,
        // historical inconsistent intercalations not accounted for
        
        // Ancient Babylonian calendar
        // Epoch reason: Babylonian reckoning of Seleucid era,
        // from Seleucus I Nicator's reconquest of Babylon in 312-1 BC
        
        /*Text("01 Nīsannu [1], 1 SE = 28 March, 311 BC")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Ancient Babylonian calendar",
                subtitle: epochString(date: gregorianCF(-310, 3, 28, .zero),
                                      generator: getBabylonTuple),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: "babylon")
        
        // Ancient Sumerian calendar
        // Epoch reason: Reign of Babylonian king Nabû-nāṣir who reformed the calendar began in 747 BC
        
        /*Text("01 Parazaŋar [1], 1 AN = 14 April, 747 BC")
            .font(.system(size: 14)).multilineTextAlignment(.center)*/
        
        CFClock(title: "Ancient Sumerian calendar",
                subtitle: epochString(date: gregorianCF(-746, 4, 14, .zero),
                                      generator: getSumerianTuple),
                delta: .zero,
                absoluteCF: nowCF,
                identifier: "sumerian")
    }
}
