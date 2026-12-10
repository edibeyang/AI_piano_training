import AVFoundation

@MainActor
final class MIDIPlayer: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var loadError: String? = nil

    private var player: AVMIDIPlayer?
    private(set) var currentURL: URL?

    func play(url: URL) {
        guard url != currentURL || !isPlaying else {
            pause()
            return
        }
        stop()
        loadError = nil
        do {
            player = try AVMIDIPlayer(contentsOf: url, soundBankURL: nil)
            player?.prepareToPlay()
            player?.play { [weak self] in
                Task { @MainActor [weak self] in
                    self?.isPlaying = false
                    self?.currentURL = nil
                }
            }
            isPlaying = true
            currentURL = url
        } catch {
            loadError = "无法加载 MIDI 文件：\(error.localizedDescription)"
        }
    }

    func pause() {
        player?.stop()
        isPlaying = false
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
        currentURL = nil
    }
}
