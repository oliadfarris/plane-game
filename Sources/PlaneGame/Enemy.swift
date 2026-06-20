import SpriteKit

/// Anything the player can shoot down for money. Helicopters and blimps are
/// both Enemies, so the game can move them, let them shoot, and pop them with
/// the same code instead of repeating it for each kind of robber.
protocol Enemy: SKNode {
    /// Money you earn for destroying this enemy.
    var moneyReward: Int { get }

    /// Drift across the sky; remove yourself once off the left edge.
    func update(deltaTime: TimeInterval, leftEdge: CGFloat)

    /// The kind of bullet this enemy fires (size and speed differ per robber).
    /// The scene decides *when* — only one robber shoots at a time.
    func makeBullet() -> EnemyBullet

    /// Take one bullet. Returns true if that hit destroyed it.
    func takeHit() -> Bool
}
