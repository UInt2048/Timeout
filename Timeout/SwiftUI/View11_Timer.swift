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
                .font(.system(size: 12)))
            .frame(height: 30)
    }
    
    var compileDate: Date? {
        let bundleName = Bundle.main.infoDictionary!["CFBundleName"] as? String ?? "Info.plist"
        if let infoPath = Bundle.main.path(forResource: bundleName, ofType: nil),
           let infoAttr = try? FileManager.default.attributesOfItem(atPath: infoPath),
           let infoDate = infoAttr[FileAttributeKey.creationDate] as? Date {
            return infoDate
        }
        return nil
    }
    
    @ViewBuilder
    var view11: some View {
        // Errors in TimeInterval, for comparison purposes
        Text("Current date as time interval:\n\(nowCF.closestDate.exactDescription)\n\n" +
             "Beginning January 1, 2129 at 00:57:36, timers trigger almost immediately instead of respecting the duration.\n" +
             "This test is integrated in the performance metric with a \(format(duration: MainView.rate)) timer, " +
             "allowing you to test if timers work as expected.\n\n" +
             "Built at: \(compileDate?.exactDescription ?? "unknown date")" )
            .multilineTextAlignment(.center)
            .font(.system(size: 12))
    }
}
