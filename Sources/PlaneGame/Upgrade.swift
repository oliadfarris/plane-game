import Foundation

/// The three ways to make your plane super. In the hangar you press 1, 2, or 3
/// to buy one level of one of these. Each level costs more than the last.
enum Upgrade: CaseIterable {
    case speed       // fly faster
    case guns        // shoot more bullets at once
    case toughness   // survive more hits

    var name: String {
        switch self {
        case .speed:     return "Speed"
        case .guns:      return "Guns"
        case .toughness: return "Toughness"
        }
    }

    /// The number key you press to buy it.
    var keyNumber: Int {
        switch self {
        case .speed:     return 1
        case .guns:      return 2
        case .toughness: return 3
        }
    }

    /// The highest level you can buy.
    var maxLevel: Int {
        switch self {
        case .speed:     return 4
        case .guns:      return 3
        case .toughness: return 3
        }
    }

    /// Cost of the NEXT level, given how many you already own. Gets pricier.
    func price(currentLevel: Int) -> Int {
        (currentLevel + 1) * 50
    }
}
