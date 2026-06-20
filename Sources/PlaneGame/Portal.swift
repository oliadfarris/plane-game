import SpriteKit

/// A swirling portal that floats in from the right. Fly your plane into it and
/// the world turns into the harder area (volcanoes and a river). It's made of
/// spinning colored rings. Bullets pass right through it — only the plane can
/// trigger it.
final class Portal: SKNode {
    private let scrollSpeed = Ground.scrollSpeed
    static let radius: CGFloat = 46

    override init() {
        super.init()
        addChild(makeBody())
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build portals in code") }

    private func makeBody() -> SKNode {
        let node = SKNode()

        // A glowing core.
        let core = SKShapeNode(circleOfRadius: Self.radius - 14)
        core.fillColor = SKColor(red: 0.5, green: 0.2, blue: 0.8, alpha: 0.55)
        core.strokeColor = .clear
        node.addChild(core)

        // Spinning colored rings.
        let ringColors: [SKColor] = [
            SKColor(red: 0.7, green: 0.3, blue: 1.0, alpha: 1),
            SKColor(red: 1.0, green: 0.3, blue: 0.9, alpha: 1),
            SKColor(red: 0.3, green: 0.9, blue: 1.0, alpha: 1),
        ]
        for (index, color) in ringColors.enumerated() {
            let ring = SKShapeNode(circleOfRadius: Self.radius - CGFloat(index) * 13)
            ring.strokeColor = color
            ring.lineWidth = 6
            ring.fillColor = .clear
            node.addChild(ring)
        }

        // Spin and gently pulse so it looks alive.
        node.run(.repeatForever(.rotate(byAngle: .pi * 2, duration: 2.5)))
        node.run(.repeatForever(.sequence([
            .scale(to: 1.1, duration: 0.7),
            .scale(to: 1.0, duration: 0.7),
        ])))
        return node
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(circleOfRadius: Self.radius - 8)
        body.isDynamic = false
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.portal
        body.contactTestBitMask = PhysicsCategory.player  // only the plane triggers it
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    /// Drift left with the world; once off the left edge, disappear.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        position.x -= scrollSpeed * CGFloat(deltaTime)
        if position.x + Self.radius < leftEdge {
            removeFromParent()
        }
    }
}
