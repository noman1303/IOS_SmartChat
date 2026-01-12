//
//  RootView.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//
import SwiftUI

struct RootView: View {

    @StateObject private var authVM = AuthViewModel()

    var body: some View {
        Group {
            if authVM.isLoggedIn {
                ChatListView()
            } else {
                LoginView()
            }
        }
        .environmentObject(authVM)
    }
}
