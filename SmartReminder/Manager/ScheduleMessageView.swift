//
//  ScheduleMessageView.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import SwiftUI

import SwiftUI

struct ScheduleMessageView: View {

    @StateObject private var viewModel = MessageViewModel()

    var body: some View {
        VStack(spacing: 20) {

            Text("Schedule Reminder")
                .font(.title2)
                .bold()

            TextField("Enter message", text: $viewModel.message)
                .textFieldStyle(.roundedBorder)

            DatePicker(
                "Select Time",
                selection: $viewModel.date,
                displayedComponents: [.date, .hourAndMinute]
            )
            .datePickerStyle(.compact)

            Button {
                viewModel.scheduleReminder()
            } label: {
                Text("Schedule Reminder")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

            Spacer()
        }
        .padding()
    }
}
