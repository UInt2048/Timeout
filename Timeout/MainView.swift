//
//  MainView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/15.
//

import SwiftUI
private import Combine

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
    
    @State public var nowCF: CFAbsoluteDate = .safeNow()
    public var nowTAI: TAIAbsoluteDate {
        TAIAbsoluteDate(absoluteCF: nowCF)
    }
    
    // For main view and menu
    @State public var viewNumber = 0
    @State public var oldViewsLeft = 0
    @State public var newViewsLeft = 0
    
    // For button pushing view
    @State public var showDetails = false
    @State public var isWaiting = false
    @State public var pass = false
    @State public var result: Duration = .zero
    
    private static let fps: Double = 1
    private static let runLoopTimer = Timer.publish(every: 1 / fps, on: .main, in: .common)
        .autoconnect()
}

extension MainView {
    func createClockInternal<T: AbsoluteDateProtocol>(delta: Duration,
                                                      date: T,
                                                      rate: Double = 1,
                                                      identifier: Any? = nil) -> some View {
        let color = Binding<Color>(get: {
            getThemeColor(date: date + delta,
                          componentsSource: ComponentsSource(identifier: identifier))
        }, set: {_ in })
        
        return AnalogClockView<T>(foregroundColor: color,
                                  delta: delta,
                                  rate: rate,
                                  componentsSource: ComponentsSource(identifier: identifier),
                                  timer: MainView.runLoopTimer)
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
            Text(MainView.flatViewNames[viewNumber]).font(.largeTitle)
        } else {
            Text("\n").font(.title)
            Text("Timeout").font(.largeTitle)
        }
    }
}

extension MainView {
    @ViewBuilder
    var leapSecondWarning: some View {
        // Negative = app clocks are fast, positive = app clocks are slow
        if nowCF.shouldWarnLeapSecond() {
            RoundedRectangle(cornerRadius: 25)
                .fill(.yellow)
                .overlay(Label("\(CFAbsoluteDate.nearLeapSecond()!.description)\n" +
                               "Smear: \(format(duration: nowCF.isPositiveLeapSecond))",
                               systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 16)))
                .frame(height: 60)
        } else {
            Spacer(minLength: 10)
        }
    }
}

extension MainView {
    var body: some View {
        VStack {
            navigationBar
            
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
        }.minimumScaleFactor(0).onReceive(MainView.runLoopTimer) { time in
            nowCF = .safeNow()
        }
    }
}

#Preview {
    MainView()
        .frame(width: 500, height: 750)
}
