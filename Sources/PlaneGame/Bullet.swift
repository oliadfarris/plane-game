import SpriteKit

/// A bullet the player shoots. For now it's a small yellow dot that flies to
/// the right and removes itself once it leaves the screen, so they don't pile
/// up forever.
final class Bullet: SKNode {
    /// How fast the bullet flies, in points per second.
    private let flightSpeed: CGFloat = 600

    override init() {
        super.init()
        addChild(makeBody())
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build bullets in code") }

    private func setUpPhysics() {
        let body = SKPhysicsBody(circleOfRadius: 5)
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.playerBullet
        body.contactTestBitMask = PhysicsCategory.enemy
        body.collisionBitMask = PhysicsCategory.none  // pass through, just report touches
        physicsBody = body
    }

    private func makeBody() -> SKShapeNode {
        let dot = SKShapeNode(circleOfRadius: 5)
        dot.fillColor = .yellow
        dot.strokeColor = .orange
        dot.lineWidth = 1
        return dot
    }

    /// Fly right; once fully past the right edge, disappear.
    func update(deltaTime: TimeInterval, rightEdge: CGFloat) {
        position.x += flightSpeed * CGFloat(deltaTime)
        if position.x - 6 > rightEdge {
            removeFromParent()
        }
    }
}
