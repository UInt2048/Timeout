//
//  MainView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/15.
//

import SwiftUI
private import Combine
import BigNum

struct MainView: View {
    @Environment(\.colorScheme) var colorScheme
    static let maxClock = 3
    static let deepNames = [["Menu"],
                            ["Now", "Local Time"],
                            ["Boot Time"],
                            ["Space"],
                            ["Dates", "Critical", "Reference"],
                            ["Calendars", "Julian", "Ancient"],
                            ["Timer Test"]]
    static let icons = ["",
                        "clock",
                        "desktopcomputer",
                        "globe",
                        "timer",
                        "calendar",
                        "hourglass"]
    
    func getColors(colorScheme: ColorScheme) -> [Color] {
        [getBeigeColor(colorScheme: colorScheme),
         .red,
         .orange,
         .yellow,
         .green,
         .blue,
         .purple,
         .pink
        ]
    }

    static let flatViewNames = deepNames.reduce([], +)
    static let maxView = flatViewNames.count - 1
    
    @State public var lastCF: CFAbsoluteDate = .safeNow()
    @State public var nowCF: CFAbsoluteDate = .safeNow()
    @State public var nowAbsolute: BigDuration = BigDuration(machTicks: mach_absolute_time())
    @State public var nowContinuous: BigDuration = BigDuration(machTicks: mach_continuous_time())
    
    public var nowTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: nowCF)
    }
    
    // For main view and menu
    @State public var viewNumber = 0
    @State public var oldViewsLeft = 0
    @State public var newViewsLeft = 0
    
    public static let rate: BigDuration = .seconds(durationRational(1, 30))
    private static let runLoopTimer = Timer.publish(every: rate.closestTimeInterval, on: .main, in: .common)
        .autoconnect()
}

extension MainView {
    @ViewBuilder
    var navigationBar: some View {
        let size: CGFloat = 16
        if viewNumber > 0 {
            ZStack {
                // Centered title
                Text(MainView.flatViewNames[viewNumber])
                    .font(.system(size: size))
                    .frame(maxWidth: .infinity, alignment: .center)

                // Put buttons to the left and right
                HStack {
                    let previousView = oldViewsLeft > 0 ? viewNumber - 1 : 0
                    
                    Button(action: {
                        viewNumber = previousView
                        if viewNumber > 0 {
                            oldViewsLeft -= 1
                            newViewsLeft += 1
                        } else {
                            oldViewsLeft = 0
                            newViewsLeft = 0
                        }
                    }) {
                        Label(getViewName(previousView), systemImage: "chevron.left")
                            .foregroundColor(.blue)
                            .font(.system(size: size))
                    }

                    Spacer()

                    if newViewsLeft > 0 {
                        Button(action: {
                            viewNumber += 1
                            oldViewsLeft += 1
                            newViewsLeft -= 1
                        }) {
                            Label(getViewName(viewNumber + 1), systemImage: "chevron.right")
                                .foregroundColor(.blue)
                                .font(.system(size: size))
                        }
                    }
                }
            }
            .padding(.horizontal) // Add padding so buttons don't touch screen edges
        } else {
            Text("Timeout")
                .font(.system(size: 18))
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

extension MainView {
    
    var leapSecondWarning: some View {
        let safeView = RoundedRectangle(cornerRadius: 25)
            .fill(.green)
            .overlay(Label("No upcoming leap seconds!",
                           systemImage: "checkmark.circle")
                .font(.system(size: 12)))
            .frame(height: 30)
        
        let nearLeapSecond = nowCF.nearLeapSecond
        
        guard let nearLeapSecond = nearLeapSecond else {
            return safeView
        }
        
        // Negative = app clocks are fast, positive = app clocks are slow
        if nowCF.shouldWarnLeapSecond {
            return RoundedRectangle(cornerRadius: 25)
                .fill(.red)
                .overlay(Label("\(nearLeapSecond.description)\n" +
                               "Smear: \(format(duration: nowCF.isPositiveLeapSecond))",
                               systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 12)))
                .frame(height: 30)
        } else {
            return RoundedRectangle(cornerRadius: 25)
                .fill(.yellow)
                .overlay(Label("A leap second has been announced for\n" +
                               "\(nearLeapSecond.description)",
                               systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 12)))
                .frame(height: 30)
        }
    }
}

extension MainView {
    var body: some View {
        VStack {
            navigationBar
            
            timerTest
            
            leapSecondWarning
            
            switch (viewNumber) {
            case 0:
                menu
            case 1:
                view01
            case 2:
                view02
            case 3:
                view03
            case 4:
                view04
            case 5:
                view05
            case 6:
                view06
            case 7:
                view07
            case 8:
                view08
            case 9:
                view09
            case 10:
                view10
            case 11:
                view11
            default:
                Text("Unimplemented")
            }
            
            Spacer(minLength: 10)
        }.onReceive(MainView.runLoopTimer) { time in
            lastCF = nowCF
            nowCF = .safeNow()
            nowAbsolute = BigDuration(machTicks: mach_absolute_time())
            nowContinuous = BigDuration(machTicks: mach_continuous_time())
        }
    }
}

#Preview {
    MainView()
        //.frame(width: 500, height: 750)
}
