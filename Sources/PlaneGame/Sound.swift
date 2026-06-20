import AVFoundation

/// Plays the game's sound effects. It loads each sound from the resource bundle
/// once and keeps a few copies so rapid sounds (like shooting) can overlap. If a
/// sound file is missing, it simply stays quiet and the game keeps working.
///
/// To use your own voice: record short clips, save them as `shoot.wav` and
/// `money.wav` in Sources/PlaneGame/Resources (same names), and they take over.
final class Sound {
    static let shared = Sound()

    private var pools: [String: [AVAudioPlayer]] = [:]
    private var nextInPool: [String: Int] = [:]
    private let poolSize = 4

    private init() {}

    /// Load a sound from the bundle so it's ready to play instantly.
    func load(_ name: String, fileExtension: String = "wav") {
        guard let url = Bundle.module.url(forResource: name, withExtension: fileExtension) else {
            return  // no file yet — stay silent
        }
        var pool: [AVAudioPlayer] = []
        for _ in 0..<poolSize {
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                pool.append(player)
            }
        }
        pools[name] = pool
        nextInPool[name] = 0
    }

    /// Play a previously-loaded sound. Cycles through the copies so several can
    /// ring out at once without cutting each other off.
    func play(_ name: String) {
        guard let pool = pools[name], !pool.isEmpty else { return }
        let index = (nextInPool[name] ?? 0) % pool.count
        nextInPool[name] = index + 1

        let player = pool[index]
        player.currentTime = 0
        player.play()
    }
}
