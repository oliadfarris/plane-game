import SpriteKit

/// The grassy ground at the bottom of the screen. It's made of two identical
/// tiles laid side by side; both slide left, and whenever one slides fully off
/// the left it jumps back to the right. That endless loop makes it look like
/// we're flying forward over the land forever.
final class Ground: SKNode {
    /// How fast the ground slides by. Buildings move at this same speed so they
    /// look planted on the ground.
    static let scrollSpeed: CGFloat = 130

    private let tileWidth: CGFloat
    private let tileHeight: CGFloat
    private var tiles: [SKNode] = []

    init(sceneWidth: CGFloat, height: CGFloat) {
        self.tileWidth = sceneWidth
        self.tileHeight = height
        super.init()

        // Two tiles, one after the other.
        for index in 0..<2 {
            let tile = makeTile()
            tile.position = CGPoint(x: CGFloat(index) * tileWidth, y: 0)
            tiles.append(tile)
            addChild(tile)
        }
    }

    required init?(coder: NSCoder) { fatalError("not used — we build the ground in code") }

    private func makeTile() -> SKNode {
        let tile = SKNode()

        let grass = SKShapeNode(rect: CGRect(x: 0, y: 0, width: tileWidth, height: tileHeight))
        grass.fillColor = SKColor(red: 0.42, green: 0.66, blue: 0.32, alpha: 1)
        grass.strokeColor = .clear
        tile.addChild(grass)

        // A darker strip along the top edge, like the lip of a hill.
        let lip = SKShapeNode(rect: CGRect(x: 0, y: tileHeight - 8, width: tileWidth, height: 8))
        lip.fillColor = SKColor(red: 0.30, green: 0.52, blue: 0.22, alpha: 1)
        lip.strokeColor = .clear
        tile.addChild(lip)

        // Scatter some bushes so the motion is easy to see.
        for _ in 0..<7 {
            let bush = SKShapeNode(circleOfRadius: CGFloat.random(in: 10...20))
            bush.fillColor = SKColor(red: 0.34, green: 0.56, blue: 0.26, alpha: 1)
            bush.strokeColor = .clear
            bush.position = CGPoint(x: CGFloat.random(in: 0...tileWidth),
                                    y: tileHeight - CGFloat.random(in: 0...12))
            tile.addChild(bush)
        }

        return tile
    }

    func update(deltaTime: TimeInterval) {
        let step = Self.scrollSpeed * CGFloat(deltaTime)
        for tile in tiles {
            tile.position.x -= step
            // When a tile is fully off the left, loop it back to the far right.
            if tile.position.x <= -tileWidth {
                tile.position.x += tileWidth * CGFloat(tiles.count)
            }
        }
    }
}
