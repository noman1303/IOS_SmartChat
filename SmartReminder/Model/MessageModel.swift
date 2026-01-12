import Foundation
import Foundation
struct MessageModel: Identifiable {
    let id: String
    let senderId: String
    let text: String
    let timestamp: Date
    let scheduledAt: Date?
    let status: String
    let repeatType: String?   // none / daily / weekly / monthly
}
