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
                            ["Mars"],
                            ["Dates", "Critical Dates", "Reference Dates"],
                            ["Calendars", "Julian Calendars", "Ancient Calendars"],
                            ["Timer Test"]]
    static let icons = ["",
                        "clock.badge.questionmark",
                        "macbook.and.iphone",
                        //"sunrise",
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
    
    public var nowTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: nowCF)
    }
    
    // For main view and menu
    @State public var viewNumber = 0
    @State public var oldViewsLeft = 0
    @State public var newViewsLeft = 0
    
    public static let rate: BigDuration = .milliseconds(50)
    private static let runLoopTimer = Timer.publish(every: rate.closestTimeInterval, on: .main, in: .common)
        .autoconnect()
}

extension MainView {
    func createClockInternal<T: AbsoluteDateProtocol>(delta: BigDuration,
                                                      date: T,
                                                      identifier: Any? = nil) -> some View {
        let source = ComponentsSource(identifier: identifier)
        
        let color = Binding<Color>(get: {
            getThemeColor(date: date + delta,
                          componentsSource: source)
        }, set: {_ in })
        
        let components = Binding<DateComponents>(get: {
            getComponents(date, componentsSource: source, identifier: identifier)
        }, set: {_ in })
        
        return AnalogClockView(foregroundColor: color,
                               components: components)
    }
}

extension MainView {
    @ViewBuilder
    var navigationBar: some View {
        if viewNumber > 0 {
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
                    Label(getViewName(previousView),
                          systemImage: "chevron.left")
                        .padding()
                        .foregroundColor(Color.blue)
                        .font(.system(size: 20))
                        .cornerRadius(10)
                }
                
                Spacer(minLength: 10)
                Text(MainView.flatViewNames[viewNumber]).font(.largeTitle)
                Spacer(minLength: 10)
                
                if newViewsLeft > 0 {
                    Button(action: {
                        viewNumber += 1
                        oldViewsLeft += 1
                        newViewsLeft -= 1
                    }) {
                        Label(getViewName(viewNumber + 1),
                              systemImage: "chevron.right")
                            .padding()
                            .foregroundColor(Color.blue)
                            .font(.system(size: 20))
                            .cornerRadius(10)
                    }
                }
            }
        } else {
            Text("\n").font(.title)
            Text("Timeout").font(.largeTitle)
        }
    }
}

extension MainView {
    
    var leapSecondWarning: some View {
        let safeView = RoundedRectangle(cornerRadius: 25)
            .fill(.green)
            .overlay(Label("No upcoming leap seconds!",
                           systemImage: "checkmark.circle")
                .font(.system(size: 16)))
            .frame(height: 60)
        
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
                    .font(.system(size: 16)))
                .frame(height: 60)
        } else {
            return RoundedRectangle(cornerRadius: 25)
                .fill(.yellow)
                .overlay(Label("A leap second has been announced for\n" +
                               "\(nearLeapSecond.description)",
                               systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 16)))
                .frame(height: 60)
        }
    }
}

extension MainView {
    var body: some View {
        VStack {
            navigationBar
            
            Spacer(minLength: 20).frame(height: 20)
            
            timerTest
            
            leapSecondWarning
            
            Spacer(minLength: 20).frame(height: 20)
            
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
        }.minimumScaleFactor(0).onReceive(MainView.runLoopTimer) { time in
            lastCF = nowCF
            nowCF = .safeNow()
        }
    }
}

#Preview {
    MainView()
        //.frame(width: 500, height: 750)
}
