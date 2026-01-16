import Foundation
import FirebaseFirestore

struct MessageModel: Identifiable {

    let id: String
    let senderId: String
    let text: String?
    let mediaURL: String?
    let type: String
    let timestamp: Date

    let isEdited: Bool
    let isDeleted: Bool

    let replyTo: ReplyModel?

    init(id: String, data: [String: Any]) {
        self.id = id
        self.senderId = data["senderId"] as? String ?? ""
        self.text = data["text"] as? String
        self.mediaURL = data["mediaURL"] as? String
        self.type = data["type"] as? String ?? "text"

        let ts = data["timestamp"] as? Timestamp
        self.timestamp = ts?.dateValue() ?? Date()

        self.isEdited = data["isEdited"] as? Bool ?? false
        self.isDeleted = data["isDeleted"] as? Bool ?? false

        if let reply = data["replyTo"] as? [String: Any] {
            self.replyTo = ReplyModel(data: reply)
        } else {
            self.replyTo = nil
        }
    }
}

struct ReplyModel {
    let messageId: String
    let senderId: String
    let text: String?
    let type: String

    init(data: [String: Any]) {
        self.messageId = data["messageId"] as? String ?? ""
        self.senderId = data["senderId"] as? String ?? ""
        self.text = data["text"] as? String
        self.type = data["type"] as? String ?? "text"
    }
}
