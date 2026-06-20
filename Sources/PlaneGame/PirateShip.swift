import SpriteKit

/// A pirate ship that sails on the river in the harder area and fires cannonballs
/// up at the plane. You can shoot it down for money like the robbers. It bobs on
/// the water as it drifts left. The scene decides when it fires (see Cannonball).
final class PirateShip: SKNode, Enemy {
    let moneyReward = 25

    private var health = 3
    private let scrollSpeed = Ground.scrollSpeed + 12  // sails a bit faster than the river
    static let bodySize = CGSize(width: 110, height: 60)

    private let hullColor = SKColor(red: 0.45, green: 0.28, blue: 0.14, alpha: 1) // wood brown
    private let hull = SKShapeNode()

    private var baseY: CGFloat?
    private var bobTime: TimeInterval = 0

    override init() {
        super.init()
        addChild(makeBody())
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build ships in code") }

    private func makeBody() -> SKNode {
        let node = SKNode()

        // Hull: a wooden trapezoid sitting in the water (deck at y = 0).
        let hullPath = CGMutablePath()
        hullPath.move(to: CGPoint(x: -55, y: 0))
        hullPath.addLine(to: CGPoint(x: 55, y: 0))
        hullPath.addLine(to: CGPoint(x: 36, y: -34))
        hullPath.addLine(to: CGPoint(x: -36, y: -34))
        hullPath.closeSubpath()
        hull.path = hullPath
        hull.fillColor = hullColor
        hull.strokeColor = .black
        hull.lineWidth = 2
        node.addChild(hull)

        // Mast.
        let mast = SKShapeNode(rectOf: CGSize(width: 4, height: 58))
        mast.fillColor = SKColor(white: 0.25, alpha: 1)
        mast.strokeColor = .clear
        mast.position = CGPoint(x: 0, y: 29)
        node.addChild(mast)

        // Sail.
        let sail = SKShapeNode(rectOf: CGSize(width: 46, height: 40), cornerRadius: 3)
        sail.fillColor = SKColor(white: 0.92, alpha: 1)
        sail.strokeColor = SKColor(white: 0.6, alpha: 1)
        sail.position = CGPoint(x: 2, y: 32)
        node.addChild(sail)

        // A little black pirate flag at the top.
        let flag = SKShapeNode(rectOf: CGSize(width: 22, height: 12))
        flag.fillColor = .black
        flag.strokeColor = .clear
        flag.position = CGPoint(x: 13, y: 58)
        node.addChild(flag)

        return node
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 100, height: 80), center: CGPoint(x: 0, y: 12))
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.enemy
        body.contactTestBitMask = PhysicsCategory.playerBullet
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        if baseY == nil { baseY = position.y }
        position.x -= scrollSpeed * CGFloat(deltaTime)
        bobTime += deltaTime
        if let baseY { position.y = baseY + CGFloat(sin(bobTime * 2.0) * 4) }  // gentle bob

        if position.x + Self.bodySize.width < leftEdge {
            removeFromParent()
        }
    }

    func takeHit() -> Bool {
        health -= 1
        flashWhenHurt()
        return health <= 0
    }

    private func flashWhenHurt() {
        hull.removeAllActions()
        hull.run(.sequence([
            .run { [hull] in hull.fillColor = .white },
            .wait(forDuration: 0.06),
            .run { [hull, hullColor] in hull.fillColor = hullColor },
        ]))
    }

    // The scene fires cannonballs for pirate ships, so this isn't used by the
    // normal one-at-a-time robber fire (pirates are excluded from it).
    func makeBullet() -> EnemyBullet { EnemyBullet() }
}
