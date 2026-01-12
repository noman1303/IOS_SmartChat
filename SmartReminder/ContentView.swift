//
//  ContentView.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//
import SwiftUI

struct ContentView: View {

    @StateObject private var vm = MessageViewModel()

    var body: some View {
        VStack(spacing: 20) {

            Text("Smart Reminder")
                .font(.title)
                .bold()

            TextEditor(text: $vm.message)
                .frame(height: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.4))
                )

            DatePicker(
                "Remind At",
                selection: $vm.date,
                in: Date()...,
                displayedComponents: [.date, .hourAndMinute]
            )

            Button("Schedule Reminder") {
                vm.scheduleReminder()
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }
}
