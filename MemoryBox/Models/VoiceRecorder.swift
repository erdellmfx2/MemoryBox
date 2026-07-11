import AVFoundation
import Foundation
import Observation

@MainActor
@Observable
final class VoiceRecorder: NSObject, AVAudioPlayerDelegate {
    enum RecorderError: LocalizedError {
        case permissionDenied
        case couldNotStart

        var errorDescription: String? {
            switch self {
            case .permissionDenied: "Microphone access is needed to save a voice memory."
            case .couldNotStart: "Memory Box could not start the recording."
            }
        }
    }

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    var isRecording = false
    var isPlaying = false
    var playbackError: String?

    override init() {
        super.init()
    }

    func startRecording(to url: URL) async throws {
        let granted = await AVAudioApplication.requestRecordPermission()
        guard granted else { throw RecorderError.permissionDenied }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try session.setActive(true)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.prepareToRecord()
        guard recorder.record() else { throw RecorderError.couldNotStart }
        self.recorder = recorder
        isRecording = true
    }

    func stopRecording() -> String? {
        guard let recorder else { return nil }
        recorder.stop()
        let path = recorder.url.absoluteString
        self.recorder = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        return path
    }

    func togglePlayback(url: URL) {
        if isPlaying {
            stopPlayback()
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = self
            player.prepareToPlay()
            guard player.play() else {
                playbackError = "The saved recording could not start playing."
                return
            }
            self.player = player
            isPlaying = true
        } catch {
            isPlaying = false
            playbackError = "The saved recording could not be played."
        }
    }

    func stopPlayback() {
        player?.stop()
        player = nil
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        self.player = nil
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?) {
        self.player = nil
        isPlaying = false
        playbackError = "Playback stopped because the recording could not be decoded."
    }
}
