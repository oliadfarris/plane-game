import Foundation

/// Labels the physics engine uses to know which things can touch which. Each
/// one is a single different bit, so the engine can tell them apart quickly.
/// When a bullet and an enemy touch, SpriteKit calls us so we can react.
enum PhysicsCategory {
    static let none: UInt32         = 0
    static let player: UInt32       = 0b0_0001
    static let playerBullet: UInt32 = 0b0_0010
    static let enemy: UInt32        = 0b0_0100
    static let enemyBullet: UInt32  = 0b0_1000
    static let building: UInt32     = 0b1_0000
    static let portal: UInt32       = 0b10_0000
    static let hazard: UInt32        = 0b100_0000  // volcano lava, etc.
}
