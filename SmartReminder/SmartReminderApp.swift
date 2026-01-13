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

    @StateObject private var authVM = AuthViewModel()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authVM)   // ✅ REQUIRED
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                PresenceManager.shared.setOnline(true)
            } else {
                PresenceManager.shared.setOnline(false)
            }
        }
    }
}
