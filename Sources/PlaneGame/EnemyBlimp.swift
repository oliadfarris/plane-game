import SpriteKit

/// A robber blimp. Big, slow, and tough: it takes several bullets to bring down,
/// flashing white each time it's hit, and pays out a lot of money when it finally
/// pops. Placeholder art is a fat purple balloon with a little basket underneath.
final class EnemyBlimp: SKNode, Enemy {
    /// How fast it drifts left — a bit slower than a helicopter.
    private let flightSpeed: CGFloat = 105

    /// Worth a lot more than a helicopter.
    let moneyReward = 30

    /// How many bullets it takes to pop it.
    private var health = 4

    static let bodySize = CGSize(width: 120, height: 70)

    private let bodyColor = SKColor(red: 0.45, green: 0.30, blue: 0.55, alpha: 1) // robber purple
    private let balloon = SKShapeNode(ellipseOf: EnemyBlimp.bodySize)

    override init() {
        super.init()
        addChild(makeBody())
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build blimps in code") }

    private func makeBody() -> SKNode {
        let container = SKNode()

        balloon.fillColor = bodyColor
        balloon.strokeColor = .black
        balloon.lineWidth = 2
        container.addChild(balloon)

        // The little basket hanging below.
        let basket = SKShapeNode(rectOf: CGSize(width: 34, height: 20), cornerRadius: 4)
        basket.fillColor = SKColor(white: 0.35, alpha: 1)
        basket.strokeColor = .black
        basket.lineWidth = 2
        basket.position = CGPoint(x: 0, y: -48)
        container.addChild(basket)

        return container
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 120, height: 92))
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.enemy
        body.contactTestBitMask = PhysicsCategory.playerBullet
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        position.x -= flightSpeed * CGFloat(deltaTime)
        if position.x + Self.bodySize.width < leftEdge {
            removeFromParent()
        }
    }

    /// Blimps lob a big, slow bullet — easier to dodge but scary to fly into.
    func makeBullet() -> EnemyBullet { EnemyBullet(radius: 9, speed: 130) }

    func takeHit() -> Bool {
        health -= 1
        flashWhenHurt()
        return health <= 0
    }

    /// Flash white for a blink so each hit is visible, even before it pops.
    private func flashWhenHurt() {
        balloon.removeAllActions()
        balloon.run(.sequence([
            .run { [balloon] in balloon.fillColor = .white },
            .wait(forDuration: 0.08),
            .run { [balloon, bodyColor] in balloon.fillColor = bodyColor },
        ]))
    }
}
