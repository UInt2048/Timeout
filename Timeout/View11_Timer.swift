//
//  TimerView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var view11: some View {
        Button(action: {
            isWaiting = true
            showDetails = true
            let d1: TAIAbsoluteDate = .safeNow()
            let length: TimeInterval = 1.0
            _ = Timer.scheduledTimer(withTimeInterval: length, repeats: false) { _ in
                let d2: TAIAbsoluteDate = .safeNow()
                result = d2 - d1
                pass = result > .milliseconds(900) && result < .milliseconds(1100)
                isWaiting = false
            }
        }) {
            Label("Test", systemImage: "hourglass")
                .padding()
                .foregroundColor(Color.blue)
                .font(.largeTitle)
                .cornerRadius(10)
        }

        if showDetails {
            Text("\n")
            let str = isWaiting ? "Testing..." : (
                "Expect: \(format(value: 1_000_000)) μs = 1 s\n" +
                "Actual: \(format(value: (result * 1_000_000).timeComponents.seconds)) μs"
            )
            Text(str).font(.title)
            if !isWaiting {
                Text(pass ? "✅ Test passed" : "❌ Test failed")
                    .font(.title)
                    .foregroundColor(pass ? .green : .red)
            }
        }
        
        Spacer(minLength: 30)
        
        // Errors in TimeInterval, for comparison purposes
        Text("UNIX error: \(format(value: 1e6 * nowCF.closestDate.timeIntervalSince1970.ulp, digits: 3)) μs\n" +
             "Absolute error: \(format(value: 1e6 * nowCF.closestDate.timeIntervalSinceReferenceDate.ulp, digits: 3)) μs\n")
        
        Text("Beginning January 1, 2129 at 00:57:36, timers trigger immediately instead of respecting the duration.\nThis test creates a 1 second timer, allowing you to test if timers work as expected.")
    }
}
