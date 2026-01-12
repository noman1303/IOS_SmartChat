//
//  SmartReminderApp.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//
import SwiftUI
import Firebase
@main
struct SmartReminderApp: App {

    init() {
        print("🚀 App Launched")
        FirebaseApp.configure()
        print("✅ Firebase Configured")
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
