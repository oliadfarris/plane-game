import SpriteKit

/// A city building. It is scenery, NOT a target — shooting it costs money, which
/// is the game's "don't shoot the buildings" rule. For now it's a grey box with
/// glowing windows; a hand-drawn PNG can replace it later. It flashes red when
/// hit so the mistake is easy to see. Each one can be a different size.
final class Building: SKNode {
    /// How much money you lose for hitting it.
    let moneyPenalty = 5

    /// How many hits it takes before the building catches fire and falls apart.
    private var health = 4

    let size: CGSize

    /// Buildings slide left at the same speed as the ground, so they look like
    /// they're planted on it as we fly past.
    private let scrollSpeed = Ground.scrollSpeed

    private let normalColor = SKColor(white: 0.55, alpha: 1)
    private let wall: SKShapeNode

    init(size: CGSize) {
        self.size = size
        self.wall = SKShapeNode(rectOf: size, cornerRadius: 4)
        super.init()
        addChild(makeBody())
        setUpPhysics()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build buildings in code") }

    private func makeBody() -> SKNode {
        let container = SKNode()

        wall.fillColor = normalColor
        wall.strokeColor = .darkGray
        wall.lineWidth = 2
        container.addChild(wall)

        // Fill the wall with a grid of lit-up windows so it reads as a building.
        // The number of rows/columns grows with the building's size.
        let windowColor = SKColor(red: 1.0, green: 0.95, blue: 0.6, alpha: 1)
        let stepX: CGFloat = 36
        let stepY: CGFloat = 40
        let cols = max(1, Int((size.width - 24) / stepX))
        let rows = max(1, Int((size.height - 24) / stepY))
        let spreadX = CGFloat(cols - 1) * stepX
        let spreadY = CGFloat(rows - 1) * stepY

        for row in 0..<rows {
            for col in 0..<cols {
                let window = SKShapeNode(rectOf: CGSize(width: 16, height: 20))
                window.fillColor = windowColor
                window.strokeColor = .clear
                window.position = CGPoint(x: CGFloat(col) * stepX - spreadX / 2,
                                          y: CGFloat(row) * stepY - spreadY / 2)
                container.addChild(window)
            }
        }

        return container
    }

    private func setUpPhysics() {
        let body = SKPhysicsBody(rectangleOf: size)
        body.isDynamic = false  // scenery: a hit never moves or breaks it
        body.categoryBitMask = PhysicsCategory.building
        body.contactTestBitMask = PhysicsCategory.playerBullet
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    /// Slide left with the world; once fully off the left edge, disappear.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat) {
        position.x -= scrollSpeed * CGFloat(deltaTime)
        if position.x + size.width < leftEdge {
            removeFromParent()
        }
    }

    /// Make a random building. Most sit on the ground in different heights, like
    /// a city skyline; about one in four floats up in the sky. The caller still
    /// sets its x (where it enters from the right).
    static func random(groundTop: CGFloat, sceneHeight: CGFloat) -> Building {
        let width = CGFloat.random(in: 70...130)
        let isFloating = Int.random(in: 0..<4) == 0

        let height: CGFloat
        let centerY: CGFloat
        if isFloating {
            height = CGFloat.random(in: 70...120)
            centerY = CGFloat.random(in: sceneHeight * 0.45 ... sceneHeight * 0.8)
        } else {
            height = CGFloat.random(in: 110...240)
            centerY = groundTop + height / 2  // sits on the ground
        }

        let building = Building(size: CGSize(width: width, height: height))
        building.position.y = centerY
        return building
    }

    /// Take one bullet. Returns true if that hit knocked the building down.
    func takeHit() -> Bool {
        health -= 1
        return health <= 0
    }

    /// Flash bright red for a good moment to show it was hit.
    func flashHit() {
        wall.removeAllActions()
        wall.run(.sequence([
            .run { [wall] in wall.fillColor = SKColor(red: 1.0, green: 0.2, blue: 0.15, alpha: 1) },
            .wait(forDuration: 0.32),
            .run { [wall, normalColor] in wall.fillColor = normalColor },
        ]))
    }
}
