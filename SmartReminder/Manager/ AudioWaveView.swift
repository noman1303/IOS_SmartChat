//
//   AudioWaveView.swift
//  SmartReminder
//
//  Created by Noman belim on 16/01/26.
//

import SwiftUI

import SwiftUI

struct AudioMessageView: View {

    let audioURL: String
    @ObservedObject private var player = AudioPlayerManager.shared

    private var isCurrent: Bool {
        player.playingURL == audioURL
    }

    var body: some View {
        HStack(spacing: 12) {
            Button {
                player.toggle(urlString: audioURL)
            } label: {
                Image(systemName: isCurrent && player.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.blue)
                    .clipShape(Circle())
            }

            // 🌊 Waveform (ONLY current message animates)
            AudioWaveView(
                progress: isCurrent ? player.progress : 0,
                duration: isCurrent ? player.duration : 1
            )

            // ⏱ Duration
            Text(timeText)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private var timeText: String {
        guard isCurrent else { return "0:00" }
        let cur = Int(player.progress)
        let total = Int(player.duration)
        return "\(format(cur)) / \(format(total))"
    }

    private func format(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}
import SwiftUI

struct AudioWaveView: View {

    let progress: Double
    let duration: Double

    private let bars = 18

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<bars, id: \.self) { index in
                Capsule()
                    .fill(isActive(index) ? Color.blue : Color.gray.opacity(0.3))
                    .frame(width: 3, height: barHeight(index))
            }
        }
    }

    private func isActive(_ index: Int) -> Bool {
        guard duration > 0 else { return false }
        let percent = progress / duration
        return Double(index) / Double(bars) <= percent
    }

    private func barHeight(_ index: Int) -> CGFloat {
        CGFloat((index % 5 + 1) * 6)
    }
}
