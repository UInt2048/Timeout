//
//  MainViewHelpers.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/23.
//

import SwiftUI

func getThemeColor(hour: Int, useMarsComponents: Bool) -> Color {
    if hour < (useMarsComponents ? 13 : 12) { // AM
        return .orange
    } else { // PM
        return .blue
    }
}

enum ComponentsSource {
    case mars
    case marsSeconds
    case earth
}

func getComponents(time: AbsoluteDate, componentsSource: ComponentsSource, identifier: Any? = nil) -> DateComponents {
    var components: DateComponents
    switch componentsSource {
    case .mars:
        components = getMarsDateComponents(date: time)
    case .marsSeconds:
        components = getMarsSecondsDateComponents(date: time)
    case .earth:
        let id = identifier as? Calendar.Identifier
        if id == .iso8601 {
            components = getGregorianDateComponents(date: time)
        } else {
            let calendar = getUTCCalendar(identifier: id)
            components = calendar.dateComponents(in: TimeZone.GMT, from: time.closestDate)
        }
    }
    
    return components
}

func getThemeColor(time: AbsoluteDate, componentsSource: ComponentsSource) -> Color {
    return getThemeColor(hour: getComponents(time: time, componentsSource: componentsSource).hour ?? 0,
                         useMarsComponents: componentsSource == .mars)
}

func getComponentsSource(identifier: Any? = nil) -> ComponentsSource {
    switch (identifier as? String) {
    case "mars":
        return .mars
    case "marsseconds":
        return .marsSeconds
    default:
        return .earth
    }
}

func usesMarsComponents(identifier: Any? = nil) -> Bool {
    getComponentsSource(identifier: identifier) == .mars
}

func getAttributedText(date: AbsoluteDate, identifier: Any? = nil) -> some View {
    var tuple: (String, String, String, String)
    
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
            abort()
        }
    } else {
        // Unimplemented
        abort()
    }
    
    let (weekday, day, month, time) = tuple
    
    let text = Text(weekday + "\n")
        .font(.system(size: 14, weight: .light, design: .serif)) +
    Text(day)
        .font(.system(size: 20)).bold() +
    Text("\n\(month)\n")
        .font(.system(size: 14, weight: .light, design: .serif)) +
    Text(roundedTimeFormatter(string: time, digits: 6))
        .font(.system(size: 17)).bold().foregroundColor(getThemeColor(time: date, componentsSource: getComponentsSource(identifier: identifier)))
    
    return text.multilineTextAlignment(.center)
}

func getAttributedDay(days: Int64, time: Duration,
                      interval: Duration) -> some View {
    // Get raw interval
    let (intervalSeconds, intervalAtto) = interval.timeComponents
    let intervalNano = intervalAtto / 1_000_000_000
    let i = format(value: intervalSeconds, digits: 0) + "." + String(format: "%06d", intervalNano / 1000)
    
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
        .font(.system(size: 16)).bold().foregroundColor(getThemeColor(hour: hour, useMarsComponents: false)) +
    Text("\n" + i)
    return text.multilineTextAlignment(.center)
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
