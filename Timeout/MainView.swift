//
//  ContentView 2.swift
//  AnalogClock
//
//  Created by Matthew Benedict on 2025/11/19.
//


//
//  ContentView.swift
//  AnalogClock
//
//  Created by Kavinkumar on 12/02/23.
//  
    
import SwiftUI

struct MultipleContentView: View {
    
    static let beige = UIColor(
        light: UIColor(red: 237/255, green: 232/255, blue: 208/255, alpha: 1),
        dark: UIColor(red: 81/255, green: 72/255, blue: 31/255, alpha: 1)
    )
    
    static let maxClock = 3
    static let deepViews = [["Menu"],
                            ["Now"],
                            ["Boot Time"],
                            ["Epochs"],
                            ["Dates", "Dates 2"],
                            ["Calendars", "Calendars 2", "Ancient Calendars"],
                            ["Timer Test"]]
    static let icons = ["",
                        "globe.badge.clock",
                        "macbook.and.iphone",
                        "calendar.badge.exclamationmark",
                        "1.calendar",
                        "calendar",
                        "timer"]
    static let colors = [Color(beige),
                         .red,
                         .orange,
                         .yellow,
                         .green,
                         .blue,
                         .purple]
    static let viewNames = deepViews.reduce([], +)
    static let maxView = viewNames.count - 1
    
    @State private var viewNumber = 0
    @State private var viewsLeft = 0
    @State private var themeColor: [Color] = Array(repeating: .red, count: maxClock + 1)
    @State private var superCurrentTime: [Date] = Array(repeating: Date(), count: maxClock + 1)
    @State private var changeRandomColor: Bool = true
    
    // For button pushing view
    @State private var showDetails = false
    @State private var isWaiting = false
    @State private var pass = false
    @State private var result: TimeInterval = 0
    
    func createClock0(index: Int, delta: Double, freeze: Double = 0) -> some View {
        return AnalogClockView(foregroundColor: $themeColor[index], delta: delta, freeze: freeze) { date in
            superCurrentTime[index] = date
            themeColor[index] = getThemeColor(time: date)
        }
    }
    
    func createClock(index: inout Int, delta: Double, freeze: Double = 0,
                     identifier: Any? = nil) -> some View {
        let ret = VStack {
            HStack {
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(MultipleContentView.beige))
                    .overlay(getAttributedText(time: superCurrentTime[index],
                                               identifier: identifier))
                createClock0(index: index, delta: delta, freeze: freeze)
            }
        }
        index += 1
        return ret
    }
    
    func createIntervalClock(index: inout Int, interval: TimeInterval, freeze: Double = 0) -> some View {
        let ret = VStack {
            HStack {
                let (days, time) = getIntervalRemainder(interval: interval)
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(MultipleContentView.beige))
                    .overlay(getAttributedDay(days: days, time: time, interval: interval))
                let delta = absoluteDelta(time - Date().timeIntervalSince1970)
                createClock0(index: index, delta: delta, freeze: freeze)
            }
        }
        index += 1
        return ret
    }
    
    func getViewName(_ index: Int) -> String {
        if index < 0 {
            return MultipleContentView.viewNames.last!
        }
        if index > MultipleContentView.maxView {
            return MultipleContentView.viewNames.first!
        }
        return MultipleContentView.viewNames[index]
    }
    
    func getDeepViewName(_ index: Int) -> String {
        MultipleContentView.deepViews[index][0]
    }
    
    func getDeepViewNumber(_ index: Int) -> Int {
        MultipleContentView.viewNames.firstIndex(of: getDeepViewName(index))!
    }
    
    func getDeepViewCount(_ index: Int) -> Int {
        MultipleContentView.deepViews[index].count
    }
    
    var body: some View {
        VStack {
            if viewNumber > 0 {
                HStack {
                    Button(action: {
                        viewNumber = 0
                        viewsLeft = 0
                    }) {
                        Label(getViewName(0), systemImage: "chevron.left")
                            .padding()
                            .foregroundColor(Color.blue)
                            .font(.system(size: 20))
                            .cornerRadius(10)
                    }
                    Spacer(minLength: 15)
                    if viewsLeft > 0 {
                        Button(action: {
                            viewNumber += 1
                            viewsLeft -= 1
                        }) {
                            Label(getViewName(viewNumber + 1), systemImage: "chevron.right")
                                .padding()
                                .foregroundColor(Color.blue)
                                .font(.system(size: 20))
                                .cornerRadius(10)
                        }
                    }
                }
                Text(MultipleContentView.viewNames[viewNumber]).font(.largeTitle)
            } else {
                Text("\n").font(.title)
                Text("Timeout").font(.largeTitle)
            }
            Spacer(minLength: 15)
            
            
            var index = 0
            let now = Date()
            
            switch (viewNumber) {
            case 0: // Home Page
                ForEach(MultipleContentView.deepViews.indices[1...],
                        id: \.self) { index in
                    Button(action: {
                        viewNumber = getDeepViewNumber(index)
                        viewsLeft = getDeepViewCount(index) - 1
                    }) {
                        Label(getDeepViewName(index), systemImage: MultipleContentView.icons[index])
                            .padding()
                            .foregroundColor(Color.black)
                            .background(MultipleContentView.colors[index])
                            .font(.system(size: 20))
                            .cornerRadius(10)
                    }
                }
                Spacer(minLength: 15)
            case 1: // Now
                // UTC time
                Text("Current UTC time").font(.system(size: 20))
                Text("Time used for other clocks")
                createClock(index: &index, delta: 0)
                
                // Local time
                Text("Current local time").font(.system(size: 20))
                Text("Now, adjusted to your time zone")
                let offset = TimeZone.current.secondsFromGMT(for: now)
                createClock(index: &index, delta: Double(offset))
                
                // Overflow
                Text("2³² seconds earlier").font(.system(size: 20))
                Text("Now, if 2038/2106 time bug was today")
                createClock(index: &index, delta: -4294967296)
                
                // Underflow
                Text("2³² seconds later").font(.system(size: 20))
                Text("Reverse of time rollover bug")
                createClock(index: &index, delta: 4294967296)
            case 2: // Boot Time
                // Boot time
                Text("Boot time").font(.system(size: 20))
                Text("Time of your device's last reboot")
                createClock(index: &index, delta: bootTimeDelta(reference: now), freeze: 1)
                
                // System time
                Text("System time").font(.system(size: 20))
                Text("Time since last boot excluding device sleep time")
                createIntervalClock(index: &index, interval: CACurrentMediaTime())
                
                // Continuous time
                Text("Continuous time").font(.system(size: 20))
                Text("System clock including device sleep time")
                createIntervalClock(index: &index, interval: getContinuousTimeInterval(ticks: mach_continuous_time()))
                
                // Uptime guess
                Text("Estimated uptime").font(.system(size: 20))
                Text("Difference between current time and boot time")
                createIntervalClock(index: &index, interval: -bootTimeDelta(reference: now))
            case 3: // Epochs
                // UNIX time
                Text("UNIX time").font(.system(size: 20))
                Text("Time since midnight on 1 January, 1970")
                createIntervalClock(index: &index, interval: now.timeIntervalSince1970)
                
                // 2038 bug (UNIX)
                Text("2³¹ seconds after Unix epoch").font(.system(size: 20))
                Text("Time to 03:14:08 on 19 January, 2038")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - 1169176448)
                
                // 2106 bug (UNIX)
                Text("2³² seconds after Unix epoch").font(.system(size: 20))
                Text("Time to 06:28:16 on 7 February, 2106")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - 3316660096)
                
                // CFAbsoluteTime
                Text("Absolute time").font(.system(size: 20))
                Text("Time since midnight on 1 January, 2001")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate)
            case 4: // Dates 1
                // Timer bug count
                // 128 years * 365.2425 days/year * 86400 seconds/day after CFAbsoluteTime epoch
                Text("Timer bug").font(.system(size: 20))
                Text("Time to 00:57:36 on 1 January, 2129")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - 4039289856)
                
                // Maximum settings date
                // 2^63 - 1 nanoseconds after CFAbsoluteTime epoch
                Text("Maximum settings date").font(.system(size: 20))
                Text("Time to 23:47:16.854775808 on 11 April, 2293")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - 9223372036.854775808)
                
                // Maximum APFS date
                // 2^64 - 1 nanoseconds after Unix epoch
                Text("Maximum APFS date").font(.system(size: 20))
                Text("Time to 23:34:33.709551616 on 21 July, 2554")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - 17468436873.709551616)
            case 5: // Dates 2
                // Minimum calendar date (JD 0)
                Text("Minimum calendar date").font(.system(size: 20))
                Text("Time since noon on 24 November, -4713")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate + 211845067200)
                
                // Maximum calendar date
                Text("Maximum calendar date").font(.system(size: 20))
                Text("Time to midnight on 7 February, 506713")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - 15927175497600)
                
                // NSDate.distantPast
                Text("Distant past").font(.system(size: 20))
                Text("Time since midnight on 30 December, 1")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - Date.distantPast.timeIntervalSinceReferenceDate)
                
                // NSDate.distantFuture
                Text("Distant future").font(.system(size: 20))
                Text("Time to midnight on 1 January, 4001")
                createIntervalClock(index: &index, interval: now.timeIntervalSinceReferenceDate - Date.distantFuture.timeIntervalSinceReferenceDate)
            case 6: // Calendars
                // TODO: Baha'i calendar?
                
                // Chinese calendar
                // Epoch reason: 2637 BC starts a 60-year cycle
                // presumed to have contained the Yellow Emperor's reign
                Text("Chinese calendar").font(.system(size: 20))
                Text("01 First Month [1], 1 1 = 15 February, -2636")
                Text("01 First Month [1], 1 78 = 2 February, 1984")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.chinese)
                
                // Hebrew calendar
                // Epoch reason: Creation of the world according to Maimonides in 1178 AD
                Text("Hebrew calendar").font(.system(size: 20))
                Text("01 Tishri [1], 1 AM = 7 September, -3760")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.hebrew)
                
                // Islamic calendar
                // Epoch reason: Hijrah (Muhammad's journey from Mecca to Medina)
                // according to Umar ibn Al-Khattab in 638 AD
                Text("Islamic calendar").font(.system(size: 20))
                Text("01 Muharram [1], 1 AH = 18 July, 622")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.islamic)
            case 7: // Calendars 2
                // Thai Buddhist calendar
                // Epoch reason: Death of Siddhartha Gautama
                // according to Thai Buddhist tradition is 11 March 544 BCE
                Text("Thai Buddhist calendar").font(.system(size: 20))
                Text("15 October [10], 2125 BE = 15 October, 1582")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.buddhist)
                
                // Indian national calendar
                // Epoch reason: Rule of king Chashtana in 78 CE
                Text("Indian national calendar").font(.system(size: 20))
                Text("01 Chaitra [1], 0 Saka = 22 March, 78")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.indian)
                
                // Ethiopic calendar
                // Annunciation of the Incarnation of Jesus on 25 March AD 9 (Julian),
                // as calculated by Annianus of Alexandria c. 400
                Text("Ethiopic calendar").font(.system(size: 20))
                Text("01 Meskerem [1], 1 ERA1 = 27 August, 8")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.ethiopicAmeteMihret)
                
                // Iranian Solar Hijri calendar
                // Epoch reason: Hijrah, but counts solar years instead of lunar years
                Text("Iranian Solar Hijri calendar").font(.system(size: 20))
                Text("01 Farvardin [1], 1 AP = 21 March, 622")
                createClock(index: &index, delta: 0,
                            identifier: Calendar.Identifier.persian)
            case 8: // Ancient Calendars
                // Julian calendar
                // Note: Inconsistent leap years in early adoption not accounted for
                // Epoch reason: Jesus' incarnation according to Dionysius in 525 AD
                Text("Julian calendar").font(.system(size: 20))
                Text("01 Martius [1], 1 AD = 27 February, 1")
                createClock(index: &index, delta: 0, identifier: "julian")
                
                // Mayan long count calendar
                // Epoch reason: Creation according to Maya
                Text("Mayan Long Count calendar").font(.system(size: 20))
                Text("00.00.00.00.00.00 = 11 August, 3114 BC")
                createClock(index: &index, delta: 0, identifier: "mayan")
                
                // The next two calendars are the same,
                // except for month names and their epoch
                // Note: This is a rules-based approximation,
                // historical inconsistent intercalations not accounted for
                
                // Ancient Babylonian calendar
                // Epoch reason: Babylonian reckoning of Seleucid era,
                // from Seleucus I Nicator's reconquest of Babylon in 312-1 BC
                Text("Ancient Babylonian calendar").font(.system(size: 20))
                Text("01 Nīsannu [1], 1 SE = 28 March, 311 BC")
                createClock(index: &index, delta: 0, identifier: "babylon")
                
                // Rules-based appr Sumerian calendar
                // Epoch reason: Reign of Babylonian king Nabû-nāṣir who reformed the calendar began in 747 BC
                Text("Ancient Sumerian calendar").font(.system(size: 20))
                Text("01 Parazaŋar [1], 1 AN = 14 April, 747 BC")
                createClock(index: &index, delta: 0, identifier: "sumerian")
            case 9: // Timer Test
                Button("Test") {
                    isWaiting = true
                    showDetails = true
                    let d1 = Date().timeIntervalSinceReferenceDate
                    let length: TimeInterval = 1
                    let factor: TimeInterval = 1e6
                    let expect = length * factor
                    _ = Timer.scheduledTimer(withTimeInterval: length, repeats: false) { _ in
                        let d2 = Date().timeIntervalSinceReferenceDate
                        result = (d2 - d1) * factor
                        let ratio = result / expect
                        pass = ratio > 0.9 && ratio < 1.1
                        isWaiting = false
                    }
                }.font(.largeTitle)

                if showDetails {
                    Text("\n")
                    let str = isWaiting ? "Testing..." : (
                        "Expect: \(format(value: 1e6)) μs = 1 s\n" +
                        "Actual: \(format(value: result)) μs\n"
                    )
                    Text(str).font(.title)
                    if !isWaiting {
                        Text(pass ? "✅ Test passed" : "❌ Test failed")
                            .font(.title)
                            .foregroundColor(pass ? .green : .red)
                    }
                }
                
                Spacer(minLength: 30)
                
                Text("Beginning January 1, 2129 at 00:57:36, timers trigger immediately instead of respecting the duration.\nThis test creates a 1 second timer, allowing you to test if timers work as expected.")
            default:
                Text("Unimplemented")
            }
        }
    }
}

struct MultipleContentView_Previews: PreviewProvider {
    static var previews: some View {
        MultipleContentView()
            /*.background(Color(UIColor.systemBackground))
            .environment(\.colorScheme, .dark)*/
    }
}
