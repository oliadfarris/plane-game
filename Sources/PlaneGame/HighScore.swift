import Foundation

/// Remembers the best wave you've ever reached, even after you quit the game.
/// It's saved on the computer with `UserDefaults`, so it's there next time.
enum HighScore {
    private static let key = "bestWave"

    static var bestWave: Int {
        UserDefaults.standard.integer(forKey: key)  // 0 if never set
    }

    /// Save this wave if it beats the record. Returns true if it's a new best.
    @discardableResult
    static func record(wave: Int) -> Bool {
        guard wave > bestWave else { return false }
        UserDefaults.standard.set(wave, forKey: key)
        return true
    }
}
