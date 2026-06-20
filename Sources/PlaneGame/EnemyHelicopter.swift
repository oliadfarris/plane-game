import SpriteKit

/// A robber helicopter. For now it's a dark-green rounded box with a spinning
/// rotor — swap in a hand-drawn PNG later. It flies in from the right, drifts
/// left across the sky, and pops when a bullet hits it.
final class EnemyHelicopter: SKNode, Enemy {
    /// How fast it flies left, in points per second.
    private let flightSpeed: CGFloat = 140

    /// How much money you earn for destroying this one.
    let moneyReward = 10

    /// Roughly how wide/tall the body is, used for the hit area and edge checks.
    static let bodySize = CGSize(width: 54, height: 26)

    override init() {
        super.init()
        addChild(makeBody())
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build helicopters in code") }

    private func makeBody() -> SKNode {
        let container = SKNode()

        let body = SKShapeNode(rectOf: Self.bodySize, cornerRadius: 10)
        body.fillColor = SKColor(red: 0.18, green: 0.42, blue: 0.22, alpha: 1) // robber green
        body.strokeColor = .black
        body.lineWidth = 2
        container.addChild(body)

        // A spinning rotor on top, just for fun.
        let rotor = SKShapeNode(rectOf: CGSize(width: 70, height: 4), cornerRadius: 2)
        rotor.fillColor = .darkGray
        rotor.strokeColor = .clear
        rotor.position = CGPoint(x: 0, y: 18)
        rotor.run(.repeatForever(.rotate(byAngle: .pi * 2, duration: 0.4)))
        container.addChild(rotor)

        return container
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 54, height: 30))
        body.isDynamic = true            // dynamic so touches are detected
        body.affectedByGravity = false   // we move it ourselves, no falling
        body.categoryBitMask = PhysicsCategory.enemy
        body.contactTestBitMask = PhysicsCategory.playerBullet
        body.collisionBitMask = PhysicsCategory.none  // don't shove other nodes
        physicsBody = body
    }

    /// Drift left; once fully off the left edge, disappear.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        position.x -= flightSpeed * CGFloat(deltaTime)
        if position.x + Self.bodySize.width < leftEdge {
            removeFromParent()
        }
    }

    /// A helicopter is fragile — a single bullet destroys it.
    func takeHit() -> Bool { true }

    /// Helicopters fire a small, fast bullet (the default).
    func makeBullet() -> EnemyBullet { EnemyBullet() }
}
