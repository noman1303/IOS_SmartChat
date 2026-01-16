//
//  NotificationManager.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import UserNotifications
import SwiftUI
import Foundation


final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {

    static let shared = NotificationDelegate()

    private override init() {}

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {

        if let message = response.notification.request.content.userInfo["message"] as? String,
           let trigger = response.notification.request.trigger as? UNCalendarNotificationTrigger {

            DispatchQueue.main.async {
                ReminderStore.shared.addReminder(
                    text: message,
                    scheduledDate: trigger.nextTriggerDate() ?? Date()
                )
            }
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
final class NotificationManager {

    static let shared = NotificationManager()
    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound]) { granted, error in
                if let error = error {
                    print("Notification permission error:", error)
                }
            }
    }

    func scheduleMessage(text: String, date: Date) {

        let content = UNMutableNotificationContent()
        content.title = "Scheduled Message"
        content.body = text
        content.sound = .default
        content.userInfo = ["message": text]

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}



struct ReminderMessage: Identifiable {
    let id = UUID()
    let text: String
    let scheduledDate: Date
    let createdAt: Date
}


final class ReminderStore: ObservableObject {

    static let shared = ReminderStore()

    @Published var reminders: [ReminderMessage] = []

    private init() {}

    func addReminder(text: String, scheduledDate: Date) {
        reminders.append(
            ReminderMessage(
                text: text,
                scheduledDate: scheduledDate,
                createdAt: Date()
            )
        )
    }
}
