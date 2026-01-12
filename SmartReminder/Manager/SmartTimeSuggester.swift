//
//  SmartTimeSuggester.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import Firebase

final class SmartTimeSuggester {

    static func suggest(from messages: [MessageModel]) -> Date {
        let hours = messages.map { Calendar.current.component(.hour, from: $0.timestamp) }
        let bestHour = Dictionary(grouping: hours, by: { $0 })
            .max { $0.value.count < $1.value.count }?.key ?? 20

        return Calendar.current.date(bySettingHour: bestHour, minute: 0, second: 0, of: Date())!
    }
}
