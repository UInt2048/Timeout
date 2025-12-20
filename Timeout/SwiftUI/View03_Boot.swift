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
        let uptimeDelta = -uptime(reference: nowCF)
        
        // Boot time
        CFClock(title: "Boot time",
                subtitle: "Time of last boot",
                delta: uptimeDelta,
                absoluteCF: nowCF)
        
        // System time
        CFClock(title: "System time",
                subtitle: "Time not asleep since last boot",
                interval: nowAbsolute,
                absoluteCF: nowCF)
        // Continuous time
        CFClock(title: "Continuous time",
                subtitle: "Time since last boot + clock drift",
                interval: nowContinuous,
                absoluteCF: nowCF)
        
        // Uptime guess
        CFClock(title: "Estimated clock drift",
                subtitle: "Clock drift + user clock changes",
                interval: nowContinuous + uptimeDelta,
                absoluteCF: nowCF)
    }
}
