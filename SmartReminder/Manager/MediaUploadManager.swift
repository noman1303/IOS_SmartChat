import Foundation          // ✅ REQUIRED
import FirebaseStorage

final class MediaUploadManager {

    static let shared = MediaUploadManager()
    private init() {}

    private let storage = Storage.storage()

    func upload(
        data: Data,
        folder: String,
        completion: @escaping (String?) -> Void
    ) {

        let fileName = UUID().uuidString
        let ref = storage.reference().child("\(folder)/\(fileName)")

        let metadata = StorageMetadata()
        metadata.contentType = contentType(for: folder)

        ref.putData(data, metadata: metadata) { _, error in
            if let error = error {
                print("❌ Upload error:", error.localizedDescription)
                completion(nil)
                return
            }

            ref.downloadURL { url, _ in
                completion(url?.absoluteString)
            }
        }
    }

    private func contentType(for folder: String) -> String {
        switch folder {
        case "audio": return "audio/m4a"
        case "videos": return "video/mp4"
        default: return "image/jpeg"
        }
    }
}
