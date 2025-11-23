//
//  MainViewHelpers.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/11/23.
//

import SwiftUI

extension UIColor {
    convenience init(
        light lightModeColor: @escaping @autoclosure () -> UIColor,
        dark darkModeColor: @escaping @autoclosure () -> UIColor
     ) {
        self.init { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .light:
                return lightModeColor()
            case .dark:
                return darkModeColor()
            case .unspecified:
                fallthrough
            @unknown default:
                return lightModeColor()
            }
        }
    }
}

extension Color {
    init(
        light lightModeColor: @escaping @autoclosure () -> Color,
        dark darkModeColor: @escaping @autoclosure () -> Color
    ) {
        self.init(UIColor(
            light: UIColor(lightModeColor()),
            dark: UIColor(darkModeColor())
        ))
    }
}

func getThemeColor(hour: Int) -> Color {
    if hour % 24 < 12 { // AM
        return .orange
    } else { // PM
        return .blue
    }
}

func getThemeColor(time: Date, identifier: Calendar.Identifier? = nil) -> Color {
    let calendar = getUTCCalendar(identifier: identifier)
    let hour = calendar.component(.hour, from: time)
    return getThemeColor(hour: hour)
}

func getAttributedText(time: Date, identifier: Any? = nil) -> some View {
    var tuple: (String, String, String, String)
    
    if identifier == nil {
        tuple = getCalendarTuple(
            time: time, calendar: getUTCCalendar())
    } else if let identifier = identifier as? Calendar.Identifier {
        tuple = getCalendarTuple(
            time: time, calendar: getUTCCalendar(identifier: identifier))
    } else if let identifier = identifier as? String {
        switch (identifier) {
        case "julian":
            tuple = getJulianTuple(time: time)
        case "mayan":
            tuple = getMayanTuple(time: time)
        case "babylon":
            tuple = getBabylonTuple(time: time)
        case "sumerian":
            tuple = getSumerianTuple(time: time)
        default:
            // Unimplemented
            abort()
        }
    } else {
        // Unimplemented
        abort()
    }
    
    let (dayOfWeek, date, month, t) = tuple
    
    let text = Text(dayOfWeek + "\n")
        .font(.system(size: 18, weight: .light, design: .serif)) +
    Text(date)
        .font(.title).bold() +
    Text("\n\(month)\n")
        .font(.system(size: 18, weight: .light, design: .serif)) +
    Text(t)
        .font(.system(size: 20)).bold().foregroundColor(getThemeColor(time: time))
    
    return text.multilineTextAlignment(.center)
}

func getAttributedDay(days: Int, time: TimeInterval,
                      interval: TimeInterval) -> some View {
    assert(time >= 0)
    let hour = Int(time) / 3600
    let remainder = Int(time) - 3600 * hour
    let minute = remainder / 60
    let second = remainder - 60 * minute
    let t = "\(hour) h, \(minute) min, \(second) sec"
    
    let text = Text("Day \(interval >= 0 ? "after" : "before")\n")
        .font(.system(size: 18, weight: .light, design: .serif)) +
    Text(format(value: abs(days)))
        .font(.title).bold() +
    Text("\n" + t)
        .font(.system(size: 18)).bold().foregroundColor(getThemeColor(hour: hour)) +
    Text("\n" + format(value: interval, digits: 3))
    return text.multilineTextAlignment(.center)
}
