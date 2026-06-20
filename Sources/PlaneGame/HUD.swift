import SpriteKit

/// The heads-up display in the top-left corner: the money counter and the wave
/// number. It only shows numbers — the scene owns the real totals and tells the
/// HUD what to display.
final class HUD: SKNode {
    private let moneyLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private let waveLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private let shieldLabel = SKLabelNode(fontNamed: "Menlo-Bold")

    override init() {
        super.init()

        style(moneyLabel, y: 0)
        style(waveLabel, y: -32)    // sits just below the money
        style(shieldLabel, y: -64)  // and below that
        addChild(moneyLabel)
        addChild(waveLabel)
        addChild(shieldLabel)

        showMoney(0)
        showWave(1)
        showShields(1)
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the HUD in code") }

    private func style(_ label: SKLabelNode, y: CGFloat) {
        label.fontSize = 24
        label.fontColor = .white
        label.horizontalAlignmentMode = .left   // grow rightward
        label.verticalAlignmentMode = .top       // anchored from its top
        label.position = CGPoint(x: 0, y: y)
    }

    func showMoney(_ amount: Int) {
        moneyLabel.text = "Money: $\(amount)"
    }

    func showWave(_ number: Int) {
        waveLabel.text = "Wave: \(number)"
    }

    func showShields(_ hits: Int) {
        // One heart per remaining hit.
        shieldLabel.text = "Plane: " + String(repeating: "♥", count: max(0, hits))
    }
}
