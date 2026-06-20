import SpriteKit

/// A faraway mountain range along the horizon. Like the ground, it's two
/// matching tiles that loop forever, but it scrolls much slower so the
/// mountains feel far in the distance (deep parallax).
final class Mountains: SKNode {
    /// Slow — slower than the clouds — because the mountains are far away.
    static let scrollSpeed: CGFloat = 22

    private let tileWidth: CGFloat
    private var tiles: [SKNode] = []

    init(sceneWidth: CGFloat, baseY: CGFloat) {
        self.tileWidth = sceneWidth
        super.init()
        for index in 0..<2 {
            let tile = makeTile()
            tile.position = CGPoint(x: CGFloat(index) * tileWidth, y: baseY)
            tiles.append(tile)
            addChild(tile)
        }
    }

    required init?(coder: NSCoder) { fatalError("not used — we build mountains in code") }

    private func makeTile() -> SKNode {
        // Fixed peak heights (as fractions of the width) so both tiles match and
        // the range loops seamlessly. Both ends are at 0 so the seam is hidden.
        let peaks: [(x: CGFloat, height: CGFloat)] = [
            (0.0, 0), (0.08, 55), (0.16, 25), (0.26, 110), (0.36, 45), (0.46, 85),
            (0.57, 30), (0.68, 125), (0.78, 50), (0.88, 80), (0.96, 35), (1.0, 0),
        ]

        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        for peak in peaks {
            path.addLine(to: CGPoint(x: peak.x * tileWidth, y: peak.height))
        }
        // Fill everything below the silhouette so there's no gap above the ground.
        path.addLine(to: CGPoint(x: tileWidth, y: -400))
        path.addLine(to: CGPoint(x: 0, y: -400))
        path.closeSubpath()

        let tile = SKNode()
        let range = SKShapeNode(path: path)
        range.fillColor = SKColor(red: 0.52, green: 0.64, blue: 0.62, alpha: 1) // hazy far-away blue-green
        range.strokeColor = .clear
        tile.addChild(range)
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
