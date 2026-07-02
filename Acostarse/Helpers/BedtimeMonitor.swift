//
//  BedtimeMonitor.swift
//  Acostar
//
//  Created by Om Chachad on 6/3/25.
//

import SwiftUI
import Combine

class BedtimeMonitor: ObservableObject {
    @AppStorage("bedtime") var bedtime: Date = Calendar.current.date(bySettingHour: 23, minute: 0, second: 0, of: Date()) ?? Date()
    @AppStorage("originalTimeZone") var originalTimeZone: String = TimeZone.current.identifier
    
    private var timer: Timer?
    private let alertManager: AlertWindowManager = AlertWindowManager.shared

    init() {
        startTimer()
    }

    private func startTimer() {
        let currentTimeSecondComponent = Calendar.current.dateComponents([.second], from: Date()).second ?? 0
        DispatchQueue.main.asyncAfter(deadline: .now() + TimeInterval(60 - currentTimeSecondComponent)) {
            self.checkBedtime()
            
            self.timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
                self.checkBedtime()
            }
        }
    }
    
    func scheduleAlertIn(minutes: Double) {
        guard minutes > 0 else { return }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + TimeInterval(minutes * 60)) {
            self.alertManager.showAlert()
        }
    }

    private func checkBedtime() {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: originalTimeZone) ?? TimeZone.current
        
        let now = calendar.dateComponents([.hour, .minute], from: Date())
        let bedtimeComponents = calendar.dateComponents([.hour, .minute], from: bedtime)
        if now.hour == bedtimeComponents.hour && now.minute == bedtimeComponents.minute {
            alertManager.showAlert()
        }
    }

    deinit {
        timer?.invalidate()
    }
}
