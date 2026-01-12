//
//  NotificationManager.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import UserNotifications

import SwiftUI
import MessageUI
import UserNotifications
import UserNotifications

class NotificationManager {

    static let shared = NotificationManager()

    func schedule(message: String, date: Date) {

        let content = UNMutableNotificationContent()
        content.title = "⏰ Reminder"
        content.body = message
        content.sound = .default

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
struct SMSComposeView: UIViewControllerRepresentable {

    let phone: String
    let message: String

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.recipients = [phone]
        vc.body = message
        vc.messageComposeDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        func messageComposeViewController(
            _ controller: MFMessageComposeViewController,
            didFinishWith result: MessageComposeResult
        ) {
            controller.dismiss(animated: true)
        }
    }
}
