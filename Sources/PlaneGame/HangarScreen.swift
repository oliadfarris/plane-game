import SpriteKit

/// The hangar between waves. The plane lands here so you can spend money to make
/// it super, then take off into the next wave. It lists the three upgrades with
/// their level and price; the scene handles the actual key presses and buying.
final class HangarScreen: SKNode {
    init(money: Int, nextWave: Int, player: PlayerPlane, sceneSize: CGSize) {
        super.init()

        let center = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)

        // Dim the flying world behind the hangar.
        let dim = SKShapeNode(rectOf: sceneSize)
        dim.fillColor = SKColor(white: 0, alpha: 0.65)
        dim.strokeColor = .clear
        dim.position = center
        addChild(dim)

        let title = SKLabelNode(fontNamed: "Menlo-Bold")
        title.text = "HANGAR"
        title.fontSize = 48
        title.fontColor = .white
        title.position = CGPoint(x: center.x, y: center.y + 150)
        addChild(title)

        let moneyLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        moneyLabel.text = "Money: $\(money)"
        moneyLabel.fontSize = 28
        moneyLabel.fontColor = SKColor(red: 1.0, green: 0.9, blue: 0.4, alpha: 1)
        moneyLabel.position = CGPoint(x: center.x, y: center.y + 100)
        addChild(moneyLabel)

        // One line per upgrade, stacked under the money.
        var y = center.y + 40
        for upgrade in Upgrade.allCases {
            addChild(makeUpgradeLine(upgrade, money: money, player: player,
                                     center: center.x, y: y))
            y -= 44
        }

        let prompt = SKLabelNode(fontNamed: "Menlo-Bold")
        prompt.text = "Press 1 / 2 / 3 to buy  •  SPACE to take off (Wave \(nextWave))"
        prompt.fontSize = 20
        prompt.fontColor = .white
        prompt.position = CGPoint(x: center.x, y: center.y - 130)
        addChild(prompt)
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the hangar in code") }

    private func makeUpgradeLine(_ upgrade: Upgrade, money: Int, player: PlayerPlane,
                                 center: CGFloat, y: CGFloat) -> SKLabelNode {
        let level = player.level(of: upgrade)
        let maxed = level >= upgrade.maxLevel
        let price = upgrade.price(currentLevel: level)

        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.fontSize = 24
        label.horizontalAlignmentMode = .center
        label.position = CGPoint(x: center, y: y)

        let levels = "Lv \(level)/\(upgrade.maxLevel)"
        if maxed {
            label.text = "\(upgrade.keyNumber)) \(upgrade.name)  \(levels)  MAX"
            label.fontColor = SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1) // gold
        } else {
            label.text = "\(upgrade.keyNumber)) \(upgrade.name)  \(levels)  $\(price)"
            // Green if you can afford it, grey if you can't.
            label.fontColor = money >= price
                ? SKColor(red: 0.5, green: 1.0, blue: 0.5, alpha: 1)
                : SKColor(white: 0.55, alpha: 1)
        }
        return label
    }
}
