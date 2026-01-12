//
//  ScheduleMessageView.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import SwiftUI

struct ScheduleMessageView: View {

    @Environment(\.dismiss) var dismiss
    @State private var date = Date()
    let onSchedule: (Date) -> Void

    var body: some View {
        VStack(spacing: 20) {

            Text("Schedule Message")
                .font(.title2)
                .bold()

            DatePicker(
                "Send At",
                selection: $date,
                in: Date()...,
                displayedComponents: [.date, .hourAndMinute]
            )

            Button("Schedule") {
                onSchedule(date)
                dismiss()
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }
}
