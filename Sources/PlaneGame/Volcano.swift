import SpriteKit

/// A volcano that sits on the ground in the harder area and spits lava up into
/// the sky every so often. The cone itself is just scenery — the erupting lava
/// is the danger. It scrolls left with the world and removes itself off-screen.
final class Volcano: SKNode {
    private let scrollSpeed = Ground.scrollSpeed
    static let size = CGSize(width: 100, height: 86)

    private var eruptTimer: TimeInterval = TimeInterval.random(in: 1.0...2.5)

    /// Where the lava comes out (the top of the cone), in scene coordinates.
    var craterPoint: CGPoint {
        CGPoint(x: position.x, y: position.y + Self.size.height)
    }

    override init() {
        super.init()
        addChild(makeBody())
    }

    required init?(coder: NSCoder) { fatalError("not used — we build volcanoes in code") }

    private func makeBody() -> SKNode {
        let node = SKNode()
        let w = Self.size.width
        let h = Self.size.height

        // The cone: a dark rocky trapezoid, base on the ground.
        let cone = SKShapeNode(path: {
            let p = CGMutablePath()
            p.move(to: CGPoint(x: -w / 2, y: 0))
            p.addLine(to: CGPoint(x: w / 2, y: 0))
            p.addLine(to: CGPoint(x: w / 4, y: h))
            p.addLine(to: CGPoint(x: -w / 4, y: h))
            p.closeSubpath()
            return p
        }())
        cone.fillColor = SKColor(red: 0.28, green: 0.18, blue: 0.16, alpha: 1)
        cone.strokeColor = .black
        cone.lineWidth = 2
        node.addChild(cone)

        // A glowing crater at the top.
        let crater = SKShapeNode(ellipseOf: CGSize(width: w / 2, height: 14))
        crater.position = CGPoint(x: 0, y: h)
        crater.fillColor = SKColor(red: 1.0, green: 0.4, blue: 0.1, alpha: 1)
        crater.strokeColor = SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1)
        crater.lineWidth = 2
        node.addChild(crater)

        return node
    }

    /// Scroll left and count down the eruption timer. Returns true on the frame
    /// it should erupt; removes itself once off the left edge.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat) -> Bool {
        position.x -= scrollSpeed * CGFloat(deltaTime)
        if position.x + Self.size.width < leftEdge {
            removeFromParent()
            return false
        }

        eruptTimer -= deltaTime
        guard eruptTimer <= 0 else { return false }
        eruptTimer = TimeInterval.random(in: 1.6...3.2)
        return true
    }
}
