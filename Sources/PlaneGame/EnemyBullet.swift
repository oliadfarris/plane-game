import SpriteKit

/// A bullet a robber shoots at you. It's a red dot that flies to the LEFT
/// (toward the player). If it touches the plane, the game is over. Helicopters
/// fire small fast ones; blimps fire bigger, slower ones — so each enemy can ask
/// for the size and speed it wants.
final class EnemyBullet: SKNode {
    private let flightSpeed: CGFloat   // points per second
    private let radius: CGFloat

    init(radius: CGFloat = 5, speed: CGFloat = 175) {
        self.radius = radius
        self.flightSpeed = speed
        super.init()
        addChild(makeBody())
        setUpPhysics()
        appearGently()
    }

    /// Fade and grow in over a moment so the bullet doesn't pop up all of a
    /// sudden — it eases onto the screen.
    private func appearGently() {
        alpha = 0
        setScale(0.2)
        run(.group([
            .fadeIn(withDuration: 0.2),
            .scale(to: 1.0, duration: 0.2),
        ]))
    }

    required init?(coder: NSCoder) { fatalError("not used — we build bullets in code") }

    private func makeBody() -> SKShapeNode {
        let dot = SKShapeNode(circleOfRadius: radius)
        dot.fillColor = .red
        dot.strokeColor = SKColor(red: 0.5, green: 0, blue: 0, alpha: 1)
        dot.lineWidth = 1
        return dot
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(circleOfRadius: radius)
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.enemyBullet
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    /// Fly left; once fully past the left edge, disappear.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        position.x -= flightSpeed * CGFloat(deltaTime)
        if position.x + radius + 1 < leftEdge {
            removeFromParent()
        }
    }
}
