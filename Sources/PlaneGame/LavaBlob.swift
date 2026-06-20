import SpriteKit

/// A glob of lava a volcano spits out. It arcs up and falls back down. If it
/// touches the plane, you lose money and your plane goes wobbly. It removes
/// itself after it lands.
final class LavaBlob: SKNode {
    override init() {
        super.init()
        let blob = SKShapeNode(circleOfRadius: 7)
        blob.fillColor = SKColor(red: 1.0, green: 0.45, blue: 0.1, alpha: 1)
        blob.strokeColor = SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1)
        blob.lineWidth = 1
        addChild(blob)
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build lava in code") }

    private func setUpPhysics() {
        let body = SKPhysicsBody(circleOfRadius: 7)
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.hazard
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    /// Launch with an arc: up and out, then fall, then disappear.
    func erupt(drift: CGFloat) {
        let up = SKAction.moveBy(x: drift * 0.4, y: CGFloat.random(in: 130...190), duration: 0.5)
        up.timingMode = .easeOut
        let down = SKAction.moveBy(x: drift * 0.6, y: -360, duration: 1.0)
        down.timingMode = .easeIn
        run(.sequence([up, down, .removeFromParent()]))
    }
}
