import SpriteKit

/// Keeps the world scrolling forever by dropping new buildings and clouds in
/// just off the right edge every so often. The scene asks it each frame and
/// adds back whatever new scenery it hands over.
final class ScenerySpawner {
    private var buildingTimer: TimeInterval = TimeInterval.random(in: 1.0...2.0)
    private var cloudTimer: TimeInterval = TimeInterval.random(in: 1.5...3.0)

    func update(deltaTime: TimeInterval, sceneSize: CGSize, groundTop: CGFloat) -> [SKNode] {
        var newScenery: [SKNode] = []

        buildingTimer -= deltaTime
        if buildingTimer <= 0 {
            buildingTimer = TimeInterval.random(in: 1.4...2.6)
            let building = Building.random(groundTop: groundTop, sceneHeight: sceneSize.height)
            building.position.x = sceneSize.width + 140
            building.zPosition = -1
            newScenery.append(building)
        }

        cloudTimer -= deltaTime
        if cloudTimer <= 0 {
            cloudTimer = TimeInterval.random(in: 2.0...4.0)
            let cloud = Cloud(speed: CGFloat.random(in: 35...55))
            cloud.position = CGPoint(x: sceneSize.width + 90,
                                     y: CGFloat.random(in: sceneSize.height * 0.55 ... sceneSize.height * 0.92))
            cloud.zPosition = -10
            cloud.setScale(CGFloat.random(in: 0.8...1.4))
            newScenery.append(cloud)
        }

        return newScenery
    }
}
