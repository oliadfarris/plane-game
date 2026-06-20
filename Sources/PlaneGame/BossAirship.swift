import SpriteKit

/// The boss: a giant robber airship. It flies in from the right, stops, and
/// bobs up and down while firing volleys at you. It takes a LOT of hits, shows a
/// health bar, and pays out big money when destroyed. Placeholder art is a huge
/// dark-red hull with a gondola and gun ports.
final class BossAirship: SKNode, Enemy {
    /// Huge payout for beating the boss.
    let moneyReward = 200

    static let bodySize = CGSize(width: 220, height: 110)

    /// Where it stops after flying in — set by whoever spawns it.
    var targetX: CGFloat = 0

    private let maxHealth = 15
    private var health = 15

    private var entered = false
    private var baseY: CGFloat?          // the center it bobs around
    private var bobTime: TimeInterval = 0
    private let entrySpeed: CGFloat = 90

    private let hullColor = SKColor(red: 0.45, green: 0.12, blue: 0.16, alpha: 1) // dark robber red
    private let hull = SKShapeNode(ellipseOf: BossAirship.bodySize)

    private let barWidth: CGFloat = 200
    private let healthFill = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 200, height: 12), cornerRadius: 2)

    override init() {
        super.init()
        addChild(makeBody())
        addChild(makeHealthBar())
        setUpPhysics()
        updateHealthBar()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the boss in code") }

    private func makeBody() -> SKNode {
        let container = SKNode()

        hull.fillColor = hullColor
        hull.strokeColor = .black
        hull.lineWidth = 3
        container.addChild(hull)

        // A darker belly stripe.
        let stripe = SKShapeNode(rect: CGRect(x: -Self.bodySize.width / 2, y: -14,
                                              width: Self.bodySize.width, height: 16))
        stripe.fillColor = SKColor(white: 0.0, alpha: 0.25)
        stripe.strokeColor = .clear
        container.addChild(stripe)

        // The gondola hanging underneath.
        let gondola = SKShapeNode(rectOf: CGSize(width: 90, height: 26), cornerRadius: 6)
        gondola.fillColor = SKColor(white: 0.25, alpha: 1)
        gondola.strokeColor = .black
        gondola.lineWidth = 2
        gondola.position = CGPoint(x: 0, y: -64)
        container.addChild(gondola)

        // Tail fins at the back (right side).
        let fin = SKShapeNode(path: {
            let p = CGMutablePath()
            p.move(to: CGPoint(x: 95, y: 0))
            p.addLine(to: CGPoint(x: 135, y: 34))
            p.addLine(to: CGPoint(x: 135, y: -34))
            p.closeSubpath()
            return p
        }())
        fin.fillColor = hullColor
        fin.strokeColor = .black
        fin.lineWidth = 2
        container.addChild(fin)

        // Gun ports along the bottom front.
        for x in stride(from: -70, through: 10, by: 40) {
            let gun = SKShapeNode(circleOfRadius: 7)
            gun.fillColor = .black
            gun.strokeColor = SKColor(white: 0.4, alpha: 1)
            gun.position = CGPoint(x: CGFloat(x), y: -52)
            container.addChild(gun)
        }

        return container
    }

    private func makeHealthBar() -> SKNode {
        let group = SKNode()
        let y = Self.bodySize.height / 2 + 26

        let back = SKShapeNode(rect: CGRect(x: -barWidth / 2, y: y - 6, width: barWidth, height: 12),
                               cornerRadius: 2)
        back.fillColor = SKColor(white: 0.1, alpha: 0.85)
        back.strokeColor = .black
        group.addChild(back)

        healthFill.position = CGPoint(x: -barWidth / 2, y: y - 6)
        healthFill.strokeColor = .clear
        group.addChild(healthFill)

        return group
    }

    private func updateHealthBar() {
        let fraction = max(0, CGFloat(health) / CGFloat(maxHealth))
        healthFill.xScale = fraction
        // Green when healthy, red when nearly beaten.
        healthFill.fillColor = fraction > 0.3
            ? SKColor(red: 0.2, green: 0.85, blue: 0.3, alpha: 1)
            : SKColor(red: 0.9, green: 0.25, blue: 0.2, alpha: 1)
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 200, height: 100))
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.enemy
        body.contactTestBitMask = PhysicsCategory.playerBullet
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        if baseY == nil { baseY = position.y }

        if !entered {
            position.x -= entrySpeed * CGFloat(deltaTime)
            if position.x <= targetX {
                position.x = targetX
                entered = true
            }
        } else if let baseY {
            bobTime += deltaTime
            position.y = baseY + CGFloat(sin(bobTime * 1.5) * 60)  // bob up and down
        }
    }

    /// The boss fires a big, slow bullet that's easy to dodge.
    func makeBullet() -> EnemyBullet { EnemyBullet(radius: 8, speed: 150) }

    func takeHit() -> Bool {
        health -= 1
        flashWhenHurt()
        updateHealthBar()
        return health <= 0
    }

    private func flashWhenHurt() {
        hull.removeAllActions()
        hull.run(.sequence([
            .run { [hull] in hull.fillColor = .white },
            .wait(forDuration: 0.05),
            .run { [hull, hullColor] in hull.fillColor = hullColor },
        ]))
    }
}
