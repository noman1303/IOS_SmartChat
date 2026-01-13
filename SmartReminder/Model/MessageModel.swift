import Foundation
import FirebaseFirestore

struct MessageModel: Identifiable {

    let id: String
    let senderId: String
    let text: String?
    let mediaURL: String?
    let type: String
    let timestamp: Date

    // Edit support
    let isEdited: Bool
    let editedAt: Date?

    init(id: String, data: [String: Any]) {

        self.id = id
        self.senderId = data["senderId"] as? String ?? ""

        self.text = data["text"] as? String
        self.mediaURL = data["mediaURL"] as? String

        // ✅ FIX: provide default
        self.type = data["type"] as? String ?? "text"

        let ts = data["timestamp"] as? Timestamp
        self.timestamp = ts?.dateValue() ?? Date()

        self.isEdited = data["isEdited"] as? Bool ?? false

        let editedTs = data["editedAt"] as? Timestamp
        self.editedAt = editedTs?.dateValue()
    }
}
