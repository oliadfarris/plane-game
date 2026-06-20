import SpriteKit

/// A fiery explosion: expanding fireballs plus tumbling debris that fall and fade
/// away. Used when a building is blown up. It cleans itself up automatically.
final class Explosion: SKNode {
    init(size: CGSize) {
        super.init()
        makeFireballs(size: size)
        makeDebris()
        run(.sequence([.wait(forDuration: 1.4), .removeFromParent()]))
    }

    required init?(coder: NSCoder) { fatalError("not used — we build explosions in code") }

    private func makeFireballs(size: CGSize) {
        let fireColors: [SKColor] = [
            .orange,
            .yellow,
            SKColor(red: 1.0, green: 0.4, blue: 0.1, alpha: 1),
            SKColor(red: 1.0, green: 0.2, blue: 0.1, alpha: 1),
        ]
        for _ in 0..<7 {
            let ball = SKShapeNode(circleOfRadius: CGFloat.random(in: 14...30))
            ball.fillColor = fireColors.randomElement()!
            ball.strokeColor = .clear
            ball.position = CGPoint(x: CGFloat.random(in: -size.width / 2 ... size.width / 2),
                                    y: CGFloat.random(in: -size.height / 2 ... size.height / 2))
            ball.zPosition = 2
            ball.setScale(0.3)
            addChild(ball)
            ball.run(.sequence([
                .group([.scale(to: 1.5, duration: 0.3), .fadeOut(withDuration: 0.55)]),
                .removeFromParent(),
            ]))
        }
    }

    private func makeDebris() {
        for _ in 0..<10 {
            let side = CGFloat.random(in: 6...14)
            let piece = SKShapeNode(rectOf: CGSize(width: side, height: side), cornerRadius: 1)
            piece.fillColor = SKColor(white: CGFloat.random(in: 0.3...0.6), alpha: 1)
            piece.strokeColor = .clear
            piece.zPosition = 1
            addChild(piece)

            // Burst outward, then fall, while tumbling and fading.
            let burst = SKAction.moveBy(x: CGFloat.random(in: -130...130),
                                        y: CGFloat.random(in: -30...150), duration: 0.5)
            burst.timingMode = .easeOut
            let fall = SKAction.moveBy(x: 0, y: -240, duration: 0.8)
            fall.timingMode = .easeIn
            piece.run(.group([
                .sequence([burst, fall]),
                .rotate(byAngle: CGFloat.random(in: -8...8), duration: 1.3),
                .sequence([.wait(forDuration: 0.7), .fadeOut(withDuration: 0.6)]),
            ]))
        }
    }
}
