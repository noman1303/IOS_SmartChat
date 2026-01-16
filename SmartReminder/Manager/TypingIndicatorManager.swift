import Foundation
import Firebase
import FirebaseAuth

final class TypingIndicatorManager {
    
    static let shared = TypingIndicatorManager()
    private let db = Firestore.firestore()
    
    private var listeners: [String: ListenerRegistration] = [:]
    private var typingTimers: [String: Timer] = [:]
    
    private init() {}
    
    // MARK: - Set Typing Status
    func setTyping(chatId: String, isTyping: Bool) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let typingRef = db.collection("chats")
            .document(chatId)
            .collection("typing")
            .document(uid)
        
        if isTyping {
            // Set typing indicator with timestamp
            typingRef.setData([
                "isTyping": true,
                "timestamp": Timestamp()
            ]) { error in
                if let error = error {
                    print("❌ Typing indicator error:", error)
                }
            }
            
            // Auto-clear typing after 5 seconds (safety net)
            typingTimers[chatId]?.invalidate()
            typingTimers[chatId] = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
                self?.setTyping(chatId: chatId, isTyping: false)
            }
        } else {
            // Clear typing indicator
            typingRef.delete { error in
                if let error = error {
                    print("❌ Clear typing error:", error)
                }
            }
            
            typingTimers[chatId]?.invalidate()
            typingTimers[chatId] = nil
        }
    }
    
    // MARK: - Listen to Other User's Typing
    func listen(chatId: String, completion: @escaping (Bool) -> Void) {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        // Remove existing listener if any
        listeners[chatId]?.remove()
        
        // Listen to typing collection
        let listener = db.collection("chats")
            .document(chatId)
            .collection("typing")
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("❌ Typing listener error:", error)
                    completion(false)
                    return
                }
                
                // Check if any other user is typing
                let isOtherUserTyping = snapshot?.documents.contains { doc in
                    let uid = doc.documentID
                    let data = doc.data()
                    let isTyping = data["isTyping"] as? Bool ?? false
                    
                    // Only consider other users
                    if uid == currentUID {
                        return false
                    }
                    
                    // Check if timestamp is recent (within last 5 seconds)
                    if let timestamp = data["timestamp"] as? Timestamp {
                        let diff = Date().timeIntervalSince(timestamp.dateValue())
                        return isTyping && diff < 5
                    }
                    
                    return isTyping
                } ?? false
                
                completion(isOtherUserTyping)
            }
        
        listeners[chatId] = listener
    }
    
    // MARK: - Stop Listening
    func stopListening(chatId: String) {
        listeners[chatId]?.remove()
        listeners.removeValue(forKey: chatId)
        
        typingTimers[chatId]?.invalidate()
        typingTimers.removeValue(forKey: chatId)
    }
    
    // MARK: - Cleanup
    func cleanup() {
        listeners.values.forEach { $0.remove() }
        listeners.removeAll()
        
        typingTimers.values.forEach { $0.invalidate() }
        typingTimers.removeAll()
    }
}
