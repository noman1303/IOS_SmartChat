//
//  RootView.swift
//  SmartReminder
//
//  Created by Noman belim on 12/01/26.
//
import SwiftUI
import SwiftUI

struct RootView: View {

    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        if authVM.isLoggedIn {
            ChatListView()
        } else {
            LoginView()
        }
    }
}
