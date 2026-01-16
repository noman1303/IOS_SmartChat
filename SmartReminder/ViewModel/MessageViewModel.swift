//
//  MessageViewModel.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import Foundation

class MessageViewModel: ObservableObject {

    @Published var message: String = ""
    @Published var date: Date = Date()

    func scheduleReminder() {
        guard !message.isEmpty else { return }

        NotificationManager.shared.scheduleMessage(
            text: message,
            date: date
        )

        // Reset UI
        message = ""
        date = Date()
    }
}
