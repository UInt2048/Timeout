//
//  AnalogClockView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/16.
//

// Originally from https://github.com/flawless-code/analog-clock-swiftui

import SwiftUI
internal import Combine
import BigNum

struct AnalogClockView: View {
    
    @Binding var foregroundColor: Color
    @State public var delta: BigDuration = .zero
    @State public var smoothSeconds: Bool = true
    @Binding public var components: BigDateComponents
    
    func getTuple(components: BigDateComponents) -> (hour: Double, minute: Double, second: Double) {
        var hour = Double(components.hour ?? 0)
        var minute = Double(components.minute ?? 0)
        var second = Double(components.second ?? 0)
        let nanosecond = 0.0 //Double(components.nanosecond ?? 0)
        
        if smoothSeconds {
            second += 1e-9 * nanosecond
        }
        minute += (1 / 60) * second
        hour += (1 / 60) * minute
        
        return (hour, minute, second)
    }
    
    var body: some View {
        GeometryReader { geometry in
            let minDimension = min(geometry.size.width, geometry.size.height)
            let borderWidth = minDimension / 15
            
            let seconds = 60
            let minutes = 60
            let hours = 12
            
            let radius = geometry.size.width / 2
            let innerRadius = radius - borderWidth
            
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            
            let center = CGPoint(x: centerX, y: centerY)
            
            let (hour, minute, second) = getTuple(components: components)
            
            // Using this circle for creating the border
            Circle()
                .foregroundColor(foregroundColor)
            
            // For clock dial
            Circle()
                .foregroundColor(.white)
                .padding(borderWidth)
            
            // Creating the ticks
            Path { path in
                for index in 0..<minutes {
                    let radian = Angle(degrees: Double(index) * (360 / Double(minutes)) - 90).radians
                    
                    let lineHeight: Double = minDimension / 25
                    
                    let x1 = centerX + innerRadius * cos(radian)
                    let y1 = centerY + innerRadius * sin(radian)
                    
                    let x2 = centerX + (innerRadius - lineHeight) * cos(radian)
                    let y2 = centerY + (innerRadius - lineHeight) * sin(radian)
                    
                    path.move(to: .init(x: x1, y: y1))
                    path.addLine(to: .init(x: x2, y: y2))
                }
                
                for index in 0..<hours {
                    let radian = Angle(degrees: Double(index) * (360 / Double(hours)) - 90).radians
                    
                    let lineHeight: Double = minDimension / 10
                    
                    let x1 = centerX + innerRadius * cos(radian)
                    let y1 = centerY + innerRadius * sin(radian)
                    
                    let x2 = centerX + (innerRadius - lineHeight) * cos(radian)
                    let y2 = centerY + (innerRadius - lineHeight) * sin(radian)
                    
                    path.move(to: .init(x: x1, y: y1))
                    path.addLine(to: .init(x: x2, y: y2))
                }
            }
            .stroke(style: StrokeStyle(lineWidth: 1, lineCap: .round))
            .foregroundColor(foregroundColor)
            
            // Drawing Seconds hand
            Path { path in
                path.move(to: center)
                
                let height = innerRadius * 0.7
                
                let radian = Angle(degrees: second * (360 / Double(seconds)) - 90).radians
                let x = centerX + height * cos(radian)
                let y = centerY + height * sin(radian)
                
                path.addLine(to: CGPoint(x: x, y: y))
            }
            .stroke(style: StrokeStyle(lineWidth: sqrt(minDimension) / 9, lineCap: .round))
            .foregroundColor(foregroundColor)
            
            // Drawing Minute hand
            Path { path in
                path.move(to: center)
                
                let height = innerRadius * 0.55
                
                let radian = Angle(degrees: minute * (360 / Double(minutes)) - 90).radians
                let x = centerX + height * cos(radian)
                let y = centerY + height * sin(radian)
                
                path.addLine(to: CGPoint(x: x, y: y))
            }
            .stroke(style: StrokeStyle(lineWidth: sqrt(minDimension) / 4, lineCap: .round))
            .foregroundColor(foregroundColor)
            
            // Drawing hour hand
            Path { path in
                path.move(to: center)
                
                let height = innerRadius * 0.4
                
                let radian = Angle(degrees: hour * (360 / Double(hours)) - 90).radians
                let x = centerX + height * cos(radian)
                let y = centerY + height * sin(radian)
                
                path.addLine(to: CGPoint(x: x, y: y))
            }
            .stroke(style: StrokeStyle(lineWidth: sqrt(minDimension) / 4, lineCap: .round))
            .foregroundColor(foregroundColor)
            
            Circle()
                .frame(width: minDimension / 15, height: minDimension / 15)
                .foregroundColor(foregroundColor)
                .position(center)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct AnalogClockPreviewWrapper: View {
    let timer = Timer.publish(every: 1/60, on: .main, in: .common).autoconnect()
    @State private var date = TAIAbsoluteDate.safeNow()

    var body: some View {
        let source = ComponentsSource(identifier: Calendar.Identifier.iso8601)
        
        let color = Binding<Color>(get: {
            getThemeColor(date: date,
                          componentsSource: source)
        }, set: {_ in })
        
        let components = Binding<BigDateComponents>(
            get: { getComponents(date, componentsSource: .earth) },
            set: { _ in }
        )

        AnalogClockView(foregroundColor: color, components: components)
            .onReceive(timer) { _ in
                date = TAIAbsoluteDate.safeNow()
            }
    }
}

#Preview {
    AnalogClockPreviewWrapper()
}
