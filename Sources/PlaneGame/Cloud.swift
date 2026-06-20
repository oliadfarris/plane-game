import SpriteKit

/// A fluffy background cloud. It drifts left slowly — slower than the buildings —
/// so the sky feels far away while the ground rushes by. That depth trick is
/// called parallax. Clouds are just decoration: bullets pass right through them.
final class Cloud: SKNode {
    private let scrollSpeed: CGFloat

    init(speed: CGFloat) {
        self.scrollSpeed = speed
        super.init()
        addChild(makeBody())
    }

    required init?(coder: NSCoder) { fatalError("not used — we build clouds in code") }

    private func makeBody() -> SKNode {
        let cloud = SKNode()
        let puffColor = SKColor(white: 1.0, alpha: 0.9)
        // A few overlapping circles make a puffy cloud shape.
        let puffs: [(CGFloat, CGFloat, CGFloat)] = [
            (-32, 0, 24), (0, 8, 32), (32, 2, 26), (0, -8, 28),
        ]
        for (x, y, radius) in puffs {
            let puff = SKShapeNode(circleOfRadius: radius)
            puff.fillColor = puffColor
            puff.strokeColor = .clear
            puff.position = CGPoint(x: x, y: y)
            cloud.addChild(puff)
        }
        return cloud
    }

    /// Drift left; once off the left edge, disappear.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        position.x -= scrollSpeed * CGFloat(deltaTime)
        if position.x + 80 < leftEdge {
            removeFromParent()
        }
    }
}
