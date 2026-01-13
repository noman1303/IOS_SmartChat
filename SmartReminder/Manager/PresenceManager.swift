//
//  PresenceManager.swift
//  SmartReminder
//
//  Created by Noman belim on 13/01/26.
//

import SwiftUI
import Firebase
import FirebaseAuth

final class PresenceManager {

    static let shared = PresenceManager()
    private let db = Firestore.firestore()

    func setOnline(_ online: Bool) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("users")
          .document(uid)
          .setData([
              "isOnline": online,
              "lastSeen": Timestamp()
          ], merge: true)
    }
}
