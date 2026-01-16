//
//  PermissionsManager.swift
//  SmartReminder
//
//  Created by Noman belim on 16/01/26.
//
import AVFoundation
import UIKit

final class PermissionsManager {
    
    static let shared = PermissionsManager()
    
    private init() {}
    
    // MARK: - Microphone Permission
    func requestMicrophonePermission(completion: @escaping (Bool) -> Void) {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            print("✅ Microphone permission already granted")
            completion(true)
            
        case .denied:
            print("❌ Microphone permission denied")
            completion(false)
            showSettingsAlert(for: "Microphone")
            
        case .undetermined:
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    if granted {
                        print("✅ Microphone permission granted")
                        completion(true)
                    } else {
                        print("❌ Microphone permission denied")
                        completion(false)
                    }
                }
            }
            
        @unknown default:
            completion(false)
        }
    }
    
    // MARK: - Show Settings Alert
    private func showSettingsAlert(for permission: String) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let rootViewController = window.rootViewController else {
            return
        }
        
        let alert = UIAlertController(
            title: "\(permission) Access Required",
            message: "Please enable \(permission) access in Settings to use this feature.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL)
            }
        })
        
        rootViewController.present(alert, animated: true)
    }
}
