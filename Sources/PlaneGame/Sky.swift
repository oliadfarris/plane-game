import SpriteKit

/// The pretty sky backdrop: a blue gradient that fades from deep blue up top to
/// pale near the horizon, plus a glowing sun. It's static and sits behind
/// everything. Built from simple colored bands so it's easy to read and tweak.
final class Sky: SKNode {
    init(size: CGSize) {
        super.init()
        addChild(makeGradient(size: size))
        addChild(makeSun(size: size))
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the sky in code") }

    private func makeGradient(size: CGSize) -> SKNode {
        let node = SKNode()
        let bands = 16
        let top = (r: 0.27, g: 0.55, b: 0.92)      // deep blue at the top
        let horizon = (r: 0.80, g: 0.91, b: 0.98)  // pale near the ground
        let bandHeight = size.height / CGFloat(bands)

        for i in 0..<bands {
            let t = CGFloat(i) / CGFloat(bands - 1)  // 0 at top, 1 at bottom
            let color = SKColor(red: lerp(top.r, horizon.r, t),
                                green: lerp(top.g, horizon.g, t),
                                blue: lerp(top.b, horizon.b, t), alpha: 1)
            let y = size.height - CGFloat(i + 1) * bandHeight
            let band = SKShapeNode(rect: CGRect(x: 0, y: y, width: size.width, height: bandHeight + 1))
            band.fillColor = color
            band.strokeColor = .clear
            node.addChild(band)
        }
        return node
    }

    /// A bright sun with a couple of soft halos around it.
    private func makeSun(size: CGSize) -> SKNode {
        let sun = SKNode()
        let center = CGPoint(x: size.width * 0.82, y: size.height * 0.80)

        let layers: [(radius: CGFloat, alpha: CGFloat)] = [(96, 0.10), (66, 0.20), (46, 1.0)]
        for layer in layers {
            let circle = SKShapeNode(circleOfRadius: layer.radius)
            circle.fillColor = SKColor(red: 1.0, green: 0.95, blue: 0.55, alpha: layer.alpha)
            circle.strokeColor = .clear
            circle.position = center
            sun.addChild(circle)
        }
        return sun
    }

    private func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }
}
