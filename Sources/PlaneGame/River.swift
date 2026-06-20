import SpriteKit

/// A river of flowing water along the bottom in the harder area. Like the ground
/// it's two looping tiles. It's only a backdrop — the scene checks whether the
/// plane has dipped below the surface and handles the danger.
final class River: SKNode {
    static let scrollSpeed = Ground.scrollSpeed

    private let tileWidth: CGFloat
    private let surfaceY: CGFloat
    private var tiles: [SKNode] = []

    init(sceneWidth: CGFloat, surfaceY: CGFloat) {
        self.tileWidth = sceneWidth
        self.surfaceY = surfaceY
        super.init()
        for index in 0..<2 {
            let tile = makeTile()
            tile.position = CGPoint(x: CGFloat(index) * tileWidth, y: 0)
            tiles.append(tile)
            addChild(tile)
        }
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the river in code") }

    private func makeTile() -> SKNode {
        let tile = SKNode()

        let water = SKShapeNode(rect: CGRect(x: 0, y: 0, width: tileWidth, height: surfaceY))
        water.fillColor = SKColor(red: 0.12, green: 0.45, blue: 0.85, alpha: 0.85)
        water.strokeColor = .clear
        tile.addChild(water)

        // A lighter strip at the very top to read as the water's surface.
        let surface = SKShapeNode(rect: CGRect(x: 0, y: surfaceY - 10, width: tileWidth, height: 10))
        surface.fillColor = SKColor(red: 0.5, green: 0.8, blue: 1.0, alpha: 0.9)
        surface.strokeColor = .clear
        tile.addChild(surface)

        // A few pale ripples.
        for _ in 0..<6 {
            let ripple = SKShapeNode(ellipseOf: CGSize(width: CGFloat.random(in: 30...70), height: 6))
            ripple.fillColor = SKColor(white: 1.0, alpha: 0.18)
            ripple.strokeColor = .clear
            ripple.position = CGPoint(x: CGFloat.random(in: 0...tileWidth),
                                      y: CGFloat.random(in: 12...(surfaceY - 16)))
            tile.addChild(ripple)
        }

        return tile
    }

    func update(deltaTime: TimeInterval) {
        let step = Self.scrollSpeed * CGFloat(deltaTime)
        for tile in tiles {
            tile.position.x -= step
            if tile.position.x <= -tileWidth {
                tile.position.x += tileWidth * CGFloat(tiles.count)
            }
        }
    }
}
