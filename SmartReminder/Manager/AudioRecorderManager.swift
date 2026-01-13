//
//  AudioRecorderManager.swift
//  SmartReminder
//
//  Created by Noman belim on 13/01/26.
//
import AVFoundation

final class AudioRecorderManager {

    static let shared = AudioRecorderManager()
    private var recorder: AVAudioRecorder?

    func startRecording() -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1
        ]

        recorder = try? AVAudioRecorder(url: url, settings: settings)
        recorder?.record()

        return url
    }

    func stopRecording() {
        recorder?.stop()
    }
}
 
import AVFoundation

final class AudioPlayerManager {

    static let shared = AudioPlayerManager()
    private var player: AVPlayer?

    func play(urlString: String) {
        guard let url = URL(string: urlString) else {
            print("❌ Invalid audio URL")
            return
        }

        player = AVPlayer(url: url)
        player?.play()
        print("▶️ Playing audio")
    }
}
