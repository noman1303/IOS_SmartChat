//
//  SmartReminderApp.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//

import SwiftUI
import Firebase
import UserNotifications

@main
struct SmartReminderApp: App {

    @StateObject private var authVM = AuthViewModel()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        FirebaseApp.configure()

        // ✅ ADD THIS
        NotificationManager.shared.requestPermission()
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authVM)
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                authVM.updatePresence(isOnline: true)
            case .background, .inactive:
                authVM.updatePresence(isOnline: false)
            default:
                break
            }
        }
    }
}
