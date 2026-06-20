import SpriteKit

/// One of the four ways the plane can move. We turn keyboard keys into these
/// so the rest of the game doesn't have to care about key codes.
enum MoveDirection {
    case up, down, left, right

    /// Map a macOS key code to a direction. Supports the arrow keys and WASD.
    init?(keyCode: UInt16) {
        switch keyCode {
        case 123, 0:  self = .left   // left arrow, A
        case 124, 2:  self = .right  // right arrow, D
        case 126, 13: self = .up     // up arrow, W
        case 125, 1:  self = .down   // down arrow, S
        default: return nil
        }
    }
}

/// The plane the player flies. It starts as a small blue triangle and visibly
/// gets more super as you buy upgrades: extra gun barrels, bigger exhaust
/// flames, a hotter color, and a glowing shield ring. (Real PNG art can replace
/// the shapes later.)
final class PlayerPlane: SKNode {
    // How "super" the plane is. Each is bought in the hangar, starting at 0.
    private(set) var speedLevel = 0
    private(set) var gunLevel = 0
    private(set) var toughnessLevel = 0

    /// How many more hits the plane can take before it's destroyed. Starts
    /// generous so the game is forgiving; Toughness adds even more.
    private(set) var hitsRemaining = 4

    // After getting hit, the plane is briefly safe (and blinks) so one cluster of
    // bullets can't drain every shield at once.
    private var safeTime: TimeInterval = 0

    // After touching lava the plane goes "wobbly" — shaky and hard to steer.
    private var wobbleTime: TimeInterval = 0

    /// How fast the plane flies — faster with each Speed level.
    private var flightSpeed: CGFloat { 320 + CGFloat(speedLevel) * 70 }

    /// How many bullets a single shot fires — more with each Guns level.
    var bulletsPerShot: Int { 1 + gunLevel }

    /// True during the brief safe window right after taking a hit.
    var isInvulnerable: Bool { safeTime > 0 }

    /// All the drawn parts live in here so we can rebuild the look on an upgrade.
    private let art = SKNode()

    override init() {
        super.init()
        addChild(art)
        setUpPhysics()
        refreshLook()
    }

    required init?(coder: NSCoder) { fatalError("not used — we build planes in code") }

    private func setUpPhysics() {
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 26))
        body.isDynamic = true
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.player
        body.contactTestBitMask = PhysicsCategory.enemyBullet
        body.collisionBitMask = PhysicsCategory.none
        physicsBody = body
    }

    /// Move based on which keys are held this frame, then stay inside `bounds`.
    func update(deltaTime: TimeInterval, pressedKeys: Set<MoveDirection>, bounds: CGRect) {
        var dx: CGFloat = 0
        var dy: CGFloat = 0
        if pressedKeys.contains(.left)  { dx -= 1 }
        if pressedKeys.contains(.right) { dx += 1 }
        if pressedKeys.contains(.up)    { dy += 1 }
        if pressedKeys.contains(.down)  { dy -= 1 }

        // Move a distance based on how much time passed, so speed feels the
        // same no matter how fast the computer draws frames.
        let step = flightSpeed * CGFloat(deltaTime)
        position.x += dx * step
        position.y += dy * step

        // Don't let the plane fly off the edge of the screen.
        let margin: CGFloat = 24
        position.x = min(max(position.x, bounds.minX + margin), bounds.maxX - margin)
        position.y = min(max(position.y, bounds.minY + margin), bounds.maxY - margin)

        // Count down the brief "safe after a hit" time.
        if safeTime > 0 { safeTime -= deltaTime }

        // While wobbly, shake around a little so it's hard to fly straight.
        if wobbleTime > 0 {
            wobbleTime -= deltaTime
            position.x += CGFloat.random(in: -2.5...2.5)
            position.y += CGFloat.random(in: -2.5...2.5)
        }
    }

    /// Make the plane go wobbly for a couple of seconds (from touching lava).
    func wobble() {
        wobbleTime = 2.0
        removeAction(forKey: "wobble")
        let shimmy = SKAction.sequence([
            .rotate(toAngle: 0.28, duration: 0.1),
            .rotate(toAngle: -0.28, duration: 0.2),
            .rotate(toAngle: 0, duration: 0.1),
        ])
        run(.sequence([.repeat(shimmy, count: 5), .rotate(toAngle: 0, duration: 0.1)]), withKey: "wobble")
    }

    // MARK: - Upgrades & damage

    /// How many levels of an upgrade the plane already has.
    func level(of upgrade: Upgrade) -> Int {
        switch upgrade {
        case .speed:     return speedLevel
        case .guns:      return gunLevel
        case .toughness: return toughnessLevel
        }
    }

    /// Buy one level of an upgrade (the scene checks the price first).
    func buy(_ upgrade: Upgrade) {
        switch upgrade {
        case .speed:     speedLevel += 1
        case .guns:      gunLevel += 1
        case .toughness: toughnessLevel += 1; hitsRemaining += 1  // a fresh shield
        }
        refreshLook()
    }

    /// Take a hit. Returns true if that destroyed the plane. While briefly safe
    /// after a previous hit, the bullet bounces off and nothing is lost.
    func takeDamage() -> Bool {
        if safeTime > 0 { return false }
        hitsRemaining -= 1
        if hitsRemaining <= 0 { return true }
        safeTime = 1.8
        blink()
        refreshLook()   // shield ring fades as shields drop
        return false
    }

    /// Lose one heart directly (used by the river, which drains over time).
    /// Returns true if that was the last heart.
    func drainHeart() -> Bool {
        hitsRemaining -= 1
        if hitsRemaining <= 0 { return true }
        blink()
        refreshLook()
        return false
    }

    /// Flash on and off for a moment so you can see you were hit (and are safe).
    private func blink() {
        let oneBlink = SKAction.sequence([
            .fadeAlpha(to: 0.3, duration: 0.15),
            .fadeAlpha(to: 1.0, duration: 0.15),
        ])
        run(.repeat(oneBlink, count: 6), withKey: "blink")
    }

    // MARK: - Looks

    /// Rebuild every drawn part from the current upgrade levels.
    private func refreshLook() {
        art.removeAllChildren()
        if toughnessLevel > 0 { art.addChild(makeShieldGlow()) }  // behind everything
        art.addChild(makeFlames())
        art.addChild(makeHull())
        addGunBarrels(to: art)
    }

    /// The triangle body. Its color gets hotter with each Speed level.
    private func makeHull() -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 22, y: 0))       // nose
        path.addLine(to: CGPoint(x: -18, y: 14))  // top of tail
        path.addLine(to: CGPoint(x: -18, y: -14)) // bottom of tail
        path.closeSubpath()

        let hull = SKShapeNode(path: path)
        hull.fillColor = hullColor()
        hull.strokeColor = .white
        hull.lineWidth = 2
        return hull
    }

    private func hullColor() -> SKColor {
        let colors: [SKColor] = [
            SKColor(red: 0.20, green: 0.45, blue: 0.95, alpha: 1), // blue
            SKColor(red: 0.10, green: 0.70, blue: 0.80, alpha: 1), // teal
            SKColor(red: 0.20, green: 0.80, blue: 0.40, alpha: 1), // green
            SKColor(red: 1.00, green: 0.60, blue: 0.10, alpha: 1), // orange
            SKColor(red: 0.95, green: 0.25, blue: 0.20, alpha: 1), // red-hot
        ]
        return colors[min(speedLevel, colors.count - 1)]
    }

    /// Little barrels at the nose — one per bullet — once you have extra guns.
    private func addGunBarrels(to node: SKNode) {
        let count = bulletsPerShot
        guard count > 1 else { return }  // the plain nose is gun enough at level 0

        let spacing: CGFloat = 16
        let firstOffset = -CGFloat(count - 1) / 2 * spacing
        for index in 0..<count {
            let y = firstOffset + CGFloat(index) * spacing

            let barrel = SKShapeNode(rectOf: CGSize(width: 12, height: 4), cornerRadius: 1)
            barrel.fillColor = SKColor(white: 0.25, alpha: 1)
            barrel.strokeColor = .clear
            barrel.position = CGPoint(x: 18, y: y)
            node.addChild(barrel)

            let tip = SKShapeNode(circleOfRadius: 2.5)
            tip.fillColor = .yellow
            tip.strokeColor = .clear
            tip.position = CGPoint(x: 26, y: y)
            node.addChild(tip)
        }
    }

    /// Exhaust flames out the back — bigger with each Speed level, and flickering.
    private func makeFlames() -> SKNode {
        let node = SKNode()
        guard speedLevel > 0 else { return node }

        let length = 10 + CGFloat(speedLevel) * 6
        let outer = makeFlameTriangle(length: length, height: 12,
                                      color: SKColor(red: 1.0, green: 0.55, blue: 0.1, alpha: 1))
        let inner = makeFlameTriangle(length: length * 0.6, height: 6,
                                      color: SKColor(red: 1.0, green: 0.9, blue: 0.35, alpha: 1))
        outer.position = CGPoint(x: -18, y: 0)
        inner.position = CGPoint(x: -18, y: 0)
        node.addChild(outer)
        node.addChild(inner)

        // A quick flicker so the flames look alive.
        node.run(.repeatForever(.sequence([
            .scaleX(to: 0.7, y: 1, duration: 0.08),
            .scaleX(to: 1.0, y: 1, duration: 0.08),
        ])))
        return node
    }

    /// A triangle pointing left (out the tail), used for the flame shapes.
    private func makeFlameTriangle(length: CGFloat, height: CGFloat, color: SKColor) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: height / 2))
        path.addLine(to: CGPoint(x: -length, y: 0))
        path.addLine(to: CGPoint(x: 0, y: -height / 2))
        path.closeSubpath()

        let flame = SKShapeNode(path: path)
        flame.fillColor = color
        flame.strokeColor = .clear
        return flame
    }

    /// A soft glowing ring that shows you have shields, gently pulsing.
    private func makeShieldGlow() -> SKNode {
        let ring = SKShapeNode(circleOfRadius: 30)
        ring.fillColor = SKColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 0.18)
        ring.strokeColor = SKColor(red: 0.5, green: 0.9, blue: 1.0, alpha: 0.7)
        ring.lineWidth = 2
        ring.run(.repeatForever(.sequence([
            .scale(to: 1.08, duration: 0.6),
            .scale(to: 1.0, duration: 0.6),
        ])))
        return ring
    }
}
