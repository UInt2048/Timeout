//
//  UIHelpers.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/16.
//

import SwiftUI
import BigNum

func getThemeColor(components: DateComponents) -> Color {
    let hour = components.hour!
    
    guard hour >= 0 && hour < 24 && !(hour == 23 && components.minute! == 59 && components.second! == 60) else {
        return .red
    }
    
    return hour >= 12 ? .blue : .orange
}

func getThemeColor(date: any AbsoluteDateProtocol, componentsSource: ComponentsSource) -> Color {
    getThemeColor(components: getComponents(date, componentsSource: componentsSource))
}

func getThemeColor(hour: Int, minute: Int, second: Int) -> Color {
    getThemeColor(components: DateComponents(hour: hour, minute: minute, second: second))
}

func getColor(colorScheme: ColorScheme, light lightColor: Color, dark darkColor: Color) -> Color {
    switch colorScheme {
    case .dark:
        return darkColor
    case .light:
        fallthrough
    default:
        return lightColor
    }
}

func getBeigeColor(colorScheme: ColorScheme) -> Color {
    getColor(colorScheme: colorScheme,
             light: Color(.sRGB, red: 237/255, green: 232/255, blue: 208/255, opacity: 1),
             dark: Color(.sRGB, red: 81/255, green: 72/255, blue: 31/255, opacity: 1))
}

func getAttributedText(date: any AbsoluteDateProtocol, identifier: Any? = nil) -> some View {
    var tuple: CalendarTuple
    
    if identifier == nil {
        tuple = getCalendarTuple(date: date, identifier: getUTCCalendar().identifier)
    } else if let identifier = identifier as? Calendar.Identifier {
        tuple = getCalendarTuple(date: date, identifier: identifier)
    } else if let identifier = identifier as? String {
        switch (identifier) {
        case "julian":
            tuple = getJulianTuple(date: date)
        case "mayan":
            tuple = getMayanTuple(date: date)
        case "babylon":
            tuple = getBabylonTuple(date: date)
        case "sumerian":
            tuple = getSumerianTuple(date: date)
        case "bahai":
            tuple = getBahaiTuple(date: date)
        case "mars":
            tuple = getMarsTuple(date: date)
        case "marsseconds":
            tuple = getMarsSecondsTuple(date: date)
        default:
            // Unimplemented
            preconditionFailure()
        }
    } else {
        // Unimplemented
        preconditionFailure()
    }
    
    let text = Text(tuple.weekday + "\n")
        .font(.system(size: 14, weight: .light, design: .serif)) +
    Text(tuple.day)
        .font(.system(size: 20)).bold() +
    Text("\n\(tuple.month)\n")
        .font(.system(size: 14, weight: .light, design: .serif)) +
    Text(roundedTimeFormatter(string: tuple.time, digits: 9))
        .font(.system(size: 17)).bold().foregroundColor(getThemeColor(date: date,
                                                                      componentsSource: ComponentsSource(identifier: identifier)))
    
    return text.multilineTextAlignment(.center)
}

func getAttributedDay(days: DurationInteger, time: BigDuration,
                      interval: BigDuration) -> some View {
    // Get raw interval
    let (intervalSeconds, intervalAtto) = interval.timeComponents
    let (intervalNano, _) = (intervalAtto / 1_000_000_000).asMixed
    
    let i = format(value: intervalSeconds) + "." + String(format: "%06d", Int(intervalNano) / 1000)
    
    // Get time
    let (timeSeconds, _) = time.timeComponents
    let result = multiplediv(timeSeconds, [3600, 60, 1])
    let (hour, minute, second) = (Int(result[0]), Int(result[1]), Int(result[2]))
    let t = "\(hour) h, \(minute) min, \(second) sec"
    
    let text = Text("Day \(interval >= .zero ? "after" : "before")\n")
        .font(.system(size: 16, weight: .light, design: .serif)) +
    Text(format(value: abs(days)))
        .font(.title).bold() +
    Text("\n" + t)
        .font(.system(size: 16)).bold().foregroundColor(getThemeColor(hour: hour, minute: minute, second: second)) +
    Text("\n" + i)
    return text.multilineTextAlignment(.center)
}

fileprivate extension BigDuration {
    static func /? (_ lhs: BigDuration, _ rhs: BigDuration) -> (q: DurationInteger, r: BigDuration) {
        precondition(rhs.timeComponents.attoseconds == 0)
        let duration = rhs.timeComponents.seconds
        
        let (seconds, attoseconds) = lhs.timeComponents
        let days = seconds / duration
        let time = mod(seconds, duration)

        return (days, BigDuration(seconds: time, attoseconds: attoseconds))
    }
}

extension MainView {
    func getViewName(_ index: Int) -> String {
        if index < 0 {
            return MainView.flatViewNames.last!
        }
        if index > MainView.maxView {
            return MainView.flatViewNames.first!
        }
        return MainView.flatViewNames[index]
    }
    
    func getDeepViewName(_ index: Int) -> String {
        MainView.deepNames[index].first!
    }
    
    func getDeepViewNumber(_ index: Int) -> Int {
        MainView.flatViewNames.firstIndex(of: getDeepViewName(index))!
    }
    
    func getDeepViewCount(_ index: Int) -> Int {
        MainView.deepNames[index].count
    }
    
    @ViewBuilder
    func createClock<T: AbsoluteDateProtocol>(delta: BigDuration,
                                              date: T,
                                              identifier: Any? = nil) -> some View {
        VStack {
            HStack {
                RoundedRectangle(cornerRadius: 25)
                    .fill(getBeigeColor(colorScheme: colorScheme))
                    .overlay(getAttributedText(date: date + delta,
                                               identifier: identifier))
                Spacer(minLength: 10)
                createClockInternal(delta: delta,
                                    date: date,
                                    identifier: identifier)
            }.frame(minWidth: 300, idealWidth: 300, maxWidth: 600, minHeight: 80, idealHeight: 120, maxHeight: 160).scaledToFit()
        }
    }

    @ViewBuilder
    func createIntervalClock<T: AbsoluteDateProtocol>(interval: BigDuration, date: T) -> some View {
        VStack {
            HStack {
                let (days, time) = interval /? .seconds(86400)
                RoundedRectangle(cornerRadius: 25)
                    .fill(getBeigeColor(colorScheme: colorScheme))
                    .overlay(getAttributedDay(days: days, time: time, interval: interval))
                Spacer(minLength: 10)
                
                let (_, delta) = -(date.representation - interval) /? .seconds(86400)
                createClockInternal(delta: delta,
                                    date: date)
            }.frame(minWidth: 300, idealWidth: 300, maxWidth: 600, minHeight: 80, idealHeight: 120, maxHeight: 160).scaledToFit()
        }
    }
    
    @ViewBuilder
    func CFClock(title: String, subtitle: String,
                 delta: BigDuration,
                 absoluteCF date: CFAbsoluteDate,
                 identifier: Any? = nil) -> some View {
        Text(title)
            .font(.system(size: 20)).multilineTextAlignment(.center)
        Text(subtitle)
            .font(.system(size: 14)).multilineTextAlignment(.center)
        createClock(delta: delta, date: date, identifier: identifier)
    }
    
    @ViewBuilder
    func CFClock(title: String, subtitle: String,
                 interval: BigDuration,
                 absoluteCF date: CFAbsoluteDate,
                 observesLeap valid: Bool) -> some View {
        Text(title)
            .font(.system(size: 20)).multilineTextAlignment(.center)
        Text(subtitle)
            .font(.system(size: 14)).multilineTextAlignment(.center)
        
        Text("This count \(valid ? "does" : "does not") observe leap seconds.")
            .font(.system(size: 14)).multilineTextAlignment(.center)
        
        createIntervalClock(interval: interval, date: date)
    }
    
    @ViewBuilder
    func CFClock(title: String, subtitle: String,
                 count: CFAbsoluteDate,
                 absoluteCF date: CFAbsoluteDate) -> some View {
        
        let range = DeltaT.global.fullLeapSecondRange
        let valid = count >= range.begin && count < range.end
        let interval = valid ? (date - count) : (date -! count)
        
        CFClock(title: title, subtitle: subtitle,
                interval: interval, absoluteCF: date,
                observesLeap: valid)
    }
    
    @ViewBuilder
    func CFClock(title: String,
                 _ julian: CFAbsoluteDate, _ gregorian: CFAbsoluteDate, _ date: Date,
                 durationCF: BigDuration, absoluteCF: CFAbsoluteDate) -> some View {
        CFClock(title: title,
                subtitle: epochLabel(reference: absoluteCF,
                                     julian, gregorian, date, durationCF: durationCF),
                count: gregorian,
                absoluteCF: absoluteCF)
    }
    
    @ViewBuilder
    func OffsetClock(title: String, subtitle: String,
                  delta: BigDuration,
                  absoluteOffset date: OffsetAbsoluteDate,
                  identifier: Any? = nil) -> some View {
        Text(title)
            .font(.system(size: 20)).multilineTextAlignment(.center)
        Text(subtitle)
            .font(.system(size: 14)).multilineTextAlignment(.center)
        createClock(delta: delta, date: date, identifier: identifier)
    }
    
    @ViewBuilder
    func TAIClock(title: String, subtitle: String,
                  delta: BigDuration,
                  absoluteTAI date: TAIAbsoluteDate,
                  identifier: Any? = nil) -> some View {
        Text(title)
            .font(.system(size: 20)).multilineTextAlignment(.center)
        Text(subtitle)
            .font(.system(size: 14)).multilineTextAlignment(.center)
        createClock(delta: delta, date: date, identifier: identifier)
    }
    
    @ViewBuilder
    func TAIClock(title: String, subtitle: String,
                  interval: BigDuration,
                  absoluteTAI date: TAIAbsoluteDate,
                  rate: DurationRational = 1) -> some View {
        Text(title)
            .font(.system(size: 20)).multilineTextAlignment(.center)
        Text(subtitle)
            .font(.system(size: 14)).multilineTextAlignment(.center)
        createIntervalClock(interval: interval, date: date)
    }

    @ViewBuilder
    func pillButton(imageName: String, text: String,
                    colorGenerator: (ColorScheme) -> Color,
                    action: @escaping @MainActor () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: imageName).frame(width: 25)
                Spacer().frame(width: 25)
                Text(text)
                Spacer(minLength: 10)
            }.frame(maxWidth: .infinity)
                .font(.system(size: 20))
                .padding(EdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32))
                .foregroundColor(.black)
                .background(colorGenerator(colorScheme))
                .clipShape(Capsule())
        }
    }
}
