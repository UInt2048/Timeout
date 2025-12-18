//
//  TimerView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI
import BigNum

extension MainView {
    @ViewBuilder
    var timerTest: some View {
        let result = nowCF - lastCF
        let result2 = result.exactTimeInterval / MainView.rate.exactTimeInterval
        let pass = result2 > durationRational(9, 10) && result2 < durationRational(11, 10)
        
        let str = "Performance: \(format(duration: result))\n(expect: \(format(duration: MainView.rate)))"
        
        RoundedRectangle(cornerRadius: 25)
            .fill(pass ? .green : .red)
            .overlay(Label(str,
                           systemImage: pass ? "checkmark.circle" : "xmark.circle")
                .font(.system(size: 16)))
            .frame(height: 40)
    }
    
    @ViewBuilder
    var view11: some View {
        // Errors in TimeInterval, for comparison purposes
        Text("UNIX error: \(format(value: DurationRational(nowCF.closestDate.timeIntervalSince1970.ulp) * 1_000_000)) μs\n" +
             "Absolute error: \(format(value: DurationRational(nowCF.closestDate.timeIntervalSinceReferenceDate.ulp) * 1_000_000)) μs\n")
        
        Text("Beginning January 1, 2129 at 00:57:36, timers trigger immediately instead of respecting the duration.\nThis test creates a \(format(duration: MainView.rate)) timer, allowing you to test if timers work as expected.")
    }
}
