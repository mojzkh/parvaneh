import Foundation
import Combine
import AVFoundation

@MainActor
final class AudioPlayerController: ObservableObject {
    @Published private(set) var currentTrack: AudioTrack?
    @Published private(set) var isPlaying = false
    @Published private(set) var errorMessage: String?
    private var player: AVPlayer?

    init() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func play(_ track: AudioTrack) {
        let url = URL(fileURLWithPath: track.id)
        guard FileManager.default.fileExists(atPath: url.path) else {
            errorMessage = "فایل در مسیر اصلی پیدا نشد. پوشه را دوباره انتخاب و اسکن کنید."
            return
        }
        currentTrack = track
        player = AVPlayer(url: url)
        player?.play()
        isPlaying = true
    }

    func togglePlayback() {
        guard let player else { return }
        if isPlaying { player.pause() } else { player.play() }
        isPlaying.toggle()
    }

    func stop() {
        player?.pause()
        player = nil
        currentTrack = nil
        isPlaying = false
    }
}