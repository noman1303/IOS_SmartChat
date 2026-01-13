//
//  TypingIndicatorManager.swift
//  SmartReminder
//
//  Created by Noman belim on 13/01/26.
//

import SwiftUI
import Firebase
import FirebaseAuth

final class TypingIndicatorManager {

    static let shared = TypingIndicatorManager()
    private let db = Firestore.firestore()

    func setTyping(chatId: String, isTyping: Bool) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("typing")
            .document(uid)
            .setData(["isTyping": isTyping])
    }

    func listen(chatId: String, completion: @escaping (Bool) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("chats")
            .document(chatId)
            .collection("typing")
            .addSnapshotListener { snap, _ in
                let typing = snap?.documents.contains {
                    $0.documentID != uid &&
                    ($0.data()["isTyping"] as? Bool == true)
                } ?? false

                completion(typing)
            }
    }
}
