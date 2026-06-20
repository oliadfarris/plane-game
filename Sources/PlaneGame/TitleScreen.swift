import SpriteKit

/// The screen you see when the game opens. It shows the game's name, how to
/// start, and your best wave so far. The scene waits for SPACE to begin.
final class TitleScreen: SKNode {
    init(bestWave: Int, sceneSize: CGSize) {
        super.init()

        let center = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)

        let dim = SKShapeNode(rectOf: sceneSize)
        dim.fillColor = SKColor(white: 0, alpha: 0.45)
        dim.strokeColor = .clear
        dim.position = center
        addChild(dim)

        let title = SKLabelNode(fontNamed: "Menlo-Bold")
        title.text = "PLANE GAME"
        title.fontSize = 64
        title.fontColor = .white
        title.position = CGPoint(x: center.x, y: center.y + 60)
        addChild(title)

        let prompt = SKLabelNode(fontNamed: "Menlo-Bold")
        prompt.text = "Press SPACE to fly!"
        prompt.fontSize = 28
        prompt.fontColor = SKColor(red: 1.0, green: 0.9, blue: 0.4, alpha: 1)
        prompt.position = CGPoint(x: center.x, y: center.y - 10)
        addChild(prompt)
        // Gently pulse the prompt so it draws the eye.
        prompt.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.4, duration: 0.6),
            .fadeAlpha(to: 1.0, duration: 0.6),
        ])))

        if bestWave > 0 {
            let best = SKLabelNode(fontNamed: "Menlo-Bold")
            best.text = "Best: Wave \(bestWave)"
            best.fontSize = 22
            best.fontColor = .white
            best.position = CGPoint(x: center.x, y: center.y - 60)
            addChild(best)
        }
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the title in code") }
}
