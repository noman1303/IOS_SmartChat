import Firebase
import FirebaseAuth

final class MessageScheduler {

    static let shared = MessageScheduler()
    private var timer: Timer?

    private init() {}

    func start(chatId: String) {
        stop()

        timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
            self.checkAndSend(chatId: chatId)
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func checkAndSend(chatId: String) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let now = Date()

        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .whereField("senderId", isEqualTo: uid)
            .whereField("status", isEqualTo: "scheduled")
            .getDocuments { snapshot, _ in

                snapshot?.documents.forEach { doc in
                    let data = doc.data()

                    guard
                        let scheduledAt = (data["scheduledAt"] as? Timestamp)?.dateValue()
                    else { return }

                    if scheduledAt <= now {

                        if let repeatType = data["repeatType"] as? String {
                            let nextDate = self.calculateNext(from: scheduledAt, type: repeatType)

                            doc.reference.updateData([
                                "scheduledAt": Timestamp(date: nextDate)
                            ])
                        } else {
                            doc.reference.updateData([
                                "status": "sent",
                                "timestamp": Timestamp(date: now)
                            ])
                        }
                    }
                }
            }
    }

    // ✅ MISSING FUNCTION (NOW FIXED)
    private func calculateNext(from date: Date, type: String) -> Date {
        let cal = Calendar.current

        switch type {
        case "daily":
            return cal.date(byAdding: .day, value: 1, to: date)!
        case "weekly":
            return cal.date(byAdding: .weekOfYear, value: 1, to: date)!
        case "monthly":
            return cal.date(byAdding: .month, value: 1, to: date)!
        default:
            return date
        }
    }
}
