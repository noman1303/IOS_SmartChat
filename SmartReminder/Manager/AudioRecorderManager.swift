import Foundation
import AVFoundation

final class AudioRecorderManager {

    static let shared = AudioRecorderManager()
    private init() {}

    private var recorder: AVAudioRecorder?
    private var recordedURL: URL?

    // MARK: - Start Recording
    func startRecording() -> URL? {
        let session = AVAudioSession.sharedInstance()

        do {
            try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker])
            try session.setActive(true)

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + ".m4a")

            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]

            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.prepareToRecord()
            recorder?.record()

            recordedURL = url

            print("🎙️ Recording started at:", url)
            return url

        } catch {
            print("❌ Audio start error:", error.localizedDescription)
            return nil
        }
    }

    // MARK: - Stop Recording
    func stopRecording() {
        guard let recorder = recorder else { return }

        recorder.stop()
        recorder.delegate = nil

        guard let url = recordedURL else { return }

        // 🔥 IMPORTANT: Calculate duration using AVAudioPlayer
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            let duration = player.duration
            let size = (try? Data(contentsOf: url).count) ?? 0

            print("🛑 Recording stopped. Duration: \(String(format: "%.2f", duration))s, File size: \(size) bytes")

        } catch {
            print("❌ Duration read error:", error.localizedDescription)
        }

        self.recorder = nil
        self.recordedURL = nil
    }
}
import Foundation
import AVFoundation
import FirebaseStorage
import Combine

final class AudioPlayerManager: ObservableObject {

    static let shared = AudioPlayerManager()

    @Published private(set) var playingURL: String?
    @Published private(set) var isPlaying = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var duration: Double = 0

    private var player: AVAudioPlayer?
    private var timer: Timer?

    private init() {}

    // MARK: - Toggle
    func toggle(urlString: String) {
        if playingURL == urlString && isPlaying {
            pause()
        } else {
            play(urlString: urlString)
        }
    }

    private func play(urlString: String) {
        stop()

        playingURL = urlString   // ⭐ KEY FIX ⭐

        let ref = Storage.storage().reference(forURL: urlString)
        let localURL = cachedFileURL(for: urlString)

        if FileManager.default.fileExists(atPath: localURL.path) {
            playLocal(url: localURL)
            return
        }

        ref.write(toFile: localURL) { _, error in
            if let error = error {
                print("❌ Firebase audio download error:", error.localizedDescription)
                return
            }
            self.playLocal(url: localURL)
        }
    }
    private func playLocal(url: URL) {
        do {
            player = try AVAudioPlayer(contentsOf: url)
            duration = player?.duration ?? 0
            player?.play()
            isPlaying = true
            startTimer()
        } catch {
            print("❌ Audio play error:", error.localizedDescription)
        }
    }
 

    // MARK: - Pause / Stop
    private func pause() {
        player?.pause()
        isPlaying = false
        stopTimer()
    }

    private func stop() {
        player?.stop()
        player = nil
        playingURL = nil
        progress = 0
        duration = 0
        isPlaying = false
        stopTimer()
    }

    // MARK: - Timer
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            guard let player = self.player else { return }
            self.progress = player.currentTime
            if !player.isPlaying {
                self.stop()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Cache Helper
    private func cachedFileURL(for remoteURL: String) -> URL {
        let fileName = remoteURL.components(separatedBy: "/").last ?? UUID().uuidString
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent(fileName)
    }
}
