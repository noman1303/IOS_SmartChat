import Foundation
import FirebaseFirestore

struct UserModel: Identifiable {
    let id: String
    let name: String
    let email: String
    let isOnline: Bool
    let lastSeen: Date?
    
    init(id: String, data: [String: Any]) {
        self.id = id
        self.name = data["name"] as? String ?? "Unknown User"
        self.email = data["email"] as? String ?? ""
        self.isOnline = data["isOnline"] as? Bool ?? false
        
        if let timestamp = data["lastSeen"] as? Timestamp {
            self.lastSeen = timestamp.dateValue()
        } else {
            self.lastSeen = nil
        }
    }
}
