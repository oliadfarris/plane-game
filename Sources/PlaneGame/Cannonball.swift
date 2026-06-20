import SpriteKit

/// A cannonball a pirate ship fires. It flies in a straight line aimed at where
/// the plane was, and counts as an enemy shot — if it hits the plane you lose a
/// heart. It removes itself after a while.
final class Cannonball: SKNode {
    override init() {
        super.init()
        let ball = SKShapeNode(circleOfRadius: 8)
        ball.fillColor = SKColor(white: 0.15, alpha: 1)
        ball.strokeColor = SKColor(white: 0.45, alpha: 1)
        ball.lineWidth = 1
        addChild(ball)
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build cannonballs in code") }

    private func setUpPhysics() {
        let body = SKPhysicsBody(circleOfRadius: 8)
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.enemyBullet
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    /// Fly from `start` toward `target`, continuing past it, then disappear.
    func launch(from start: CGPoint, toward target: CGPoint) {
        let dx = target.x - start.x
        let dy = target.y - start.y
        let distance = max(1, hypot(dx, dy))
        let speed: CGFloat = 260
        let duration: TimeInterval = 2.2
        let travel = speed * CGFloat(duration) / distance
        run(.sequence([
            .moveBy(x: dx * travel, y: dy * travel, duration: duration),
            .removeFromParent(),
        ]))
    }
}
