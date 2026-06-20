import SpriteKit

/// The "GAME OVER" overlay that appears when the plane is hit. It dims the game
/// behind it, shows how much money you made and how far you got, and tells you
/// how to play again. The scene listens for the SPACE key to actually restart.
final class GameOverScreen: SKNode {
    init(money: Int, waveReached: Int, bestWave: Int, isNewBest: Bool, sceneSize: CGSize) {
        super.init()

        let center = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)

        // Darken everything behind the screen.
        let dim = SKShapeNode(rectOf: sceneSize)
        dim.fillColor = SKColor(white: 0, alpha: 0.6)
        dim.strokeColor = .clear
        dim.position = center
        addChild(dim)

        let title = SKLabelNode(fontNamed: "Menlo-Bold")
        title.text = "GAME OVER"
        title.fontSize = 52
        title.fontColor = .white
        title.position = CGPoint(x: center.x, y: center.y + 80)
        addChild(title)

        let score = SKLabelNode(fontNamed: "Menlo-Bold")
        score.text = "You made $\(money)"
        score.fontSize = 28
        score.fontColor = SKColor(red: 1.0, green: 0.9, blue: 0.4, alpha: 1)
        score.position = CGPoint(x: center.x, y: center.y + 30)
        addChild(score)

        let reached = SKLabelNode(fontNamed: "Menlo-Bold")
        reached.text = "You reached Wave \(waveReached)"
        reached.fontSize = 24
        reached.fontColor = .white
        reached.position = CGPoint(x: center.x, y: center.y - 6)
        addChild(reached)

        let best = SKLabelNode(fontNamed: "Menlo-Bold")
        best.text = isNewBest ? "NEW BEST! Wave \(bestWave)" : "Best: Wave \(bestWave)"
        best.fontSize = 24
        best.fontColor = isNewBest
            ? SKColor(red: 0.5, green: 1.0, blue: 0.5, alpha: 1)
            : .white
        best.position = CGPoint(x: center.x, y: center.y - 38)
        addChild(best)

        let prompt = SKLabelNode(fontNamed: "Menlo-Bold")
        prompt.text = "Press SPACE to play again"
        prompt.fontSize = 22
        prompt.fontColor = .white
        prompt.position = CGPoint(x: center.x, y: center.y - 80)
        addChild(prompt)
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the screen in code") }
}
