//
//  MediaUploadManager.swift
//  SmartReminder
//
//  Created by Noman belim on 13/01/26.
//
import FirebaseStorage
import UIKit

final class MediaUploadManager {

    static let shared = MediaUploadManager()
    private let storage = Storage.storage()

    func upload(
        data: Data,
        folder: String,
        completion: @escaping (String?) -> Void
    ) {
        print("⬆️ Starting upload. Size:", data.count)

        let fileName = UUID().uuidString
        let ref = storage.reference()
            .child(folder)
            .child(fileName)

        ref.putData(data, metadata: nil) { _, error in
            if let error = error {
                print("❌ Upload error:", error.localizedDescription)
                completion(nil)
                return
            }

            print("✅ Upload finished")

            ref.downloadURL { url, error in
                if let error = error {
                    print("❌ URL error:", error.localizedDescription)
                    completion(nil)
                    return
                }

                print("✅ Download URL:", url?.absoluteString ?? "nil")
                completion(url?.absoluteString)
            }
        }
    }
}
