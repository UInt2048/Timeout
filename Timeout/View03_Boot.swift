//
//  BootView.swift
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/17.
//

import SwiftUI

extension MainView {
    @ViewBuilder
    var view03: some View {
        // Boot time
        CFClock(title: "Boot time",
                subtitle: "Time of last boot",
                delta: -uptime(reference: nowCF),
                absoluteCF: nowCF,
                rate: 0)
        
        // System time
        CFClock(title: "System time",
                subtitle: "Time not asleep since last boot",
                interval: Duration(machTicks: mach_absolute_time()),
                absoluteCF: nowCF,
                observesLeap: false)
        // Continuous time
        CFClock(title: "Continuous time",
                subtitle: "Time since last boot + clock drift",
                interval: Duration(machTicks: mach_continuous_time()),
                absoluteCF: nowCF,
                observesLeap: false)
        
        // Uptime guess
        CFClock(title: "Estimated uptime",
                subtitle: "Time since last boot + user clock changes",
                interval: uptime(reference: nowCF),
                absoluteCF: nowCF,
                observesLeap: false)
    }
}
