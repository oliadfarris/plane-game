import SpriteKit

/// Runs the game in waves. Each wave sends a batch of robbers; once they're all
/// gone, it reports the wave as cleared so the scene can pull the plane into the
/// hangar. The scene then calls `startNextWave()` to launch the next, bigger,
/// faster, blimp-heavier wave.
final class WaveManager {
    private(set) var wave = 0

    // A wave goes: spawn all its robbers -> wait for the screen to clear -> done.
    // While "done" it spawns nothing, until the scene starts the next wave.
    private enum Phase { case spawning, clearing, done }
    private var phase: Phase = .done

    private var robbersLeftToSpawn = 0
    private var spawnTimer: TimeInterval = 0
    private var currentGap: TimeInterval = 2.0   // seconds between spawns
    private var blimpChance = 0.2

    /// Every third wave is a boss fight instead of a batch of robbers.
    private(set) var isBossWave = false

    /// What the scene should do this frame.
    struct Update {
        var robberToAdd: SKNode?
        var waveCleared = false   // true on the one frame the wave is finished
    }

    /// Begin the next wave; returns the new wave number (for the banner/HUD).
    @discardableResult
    func startNextWave() -> Int {
        wave += 1
        isBossWave = (wave % 3 == 0)
        spawnTimer = 0   // first robber/boss of the wave arrives right away

        if isBossWave {
            robbersLeftToSpawn = 1   // just the boss
        } else {
            // Each wave: a few more robbers, slightly shorter gaps, a few more
            // blimps — but it ramps up very gently.
            robbersLeftToSpawn = 2 + (wave - 1)
            currentGap = max(1.3, 2.4 - Double(wave - 1) * 0.12)
            blimpChance = min(0.3, 0.12 + Double(wave - 1) * 0.04)
        }

        phase = .spawning
        return wave
    }

    func update(deltaTime: TimeInterval, liveEnemyCount: Int, sceneSize: CGSize) -> Update {
        switch phase {
        case .done:
            break

        case .spawning:
            if robbersLeftToSpawn <= 0 {
                phase = .clearing   // all sent; now wait for the screen to clear
                break
            }
            spawnTimer -= deltaTime
            if spawnTimer <= 0 {
                spawnTimer = currentGap
                robbersLeftToSpawn -= 1
                return Update(robberToAdd: makeRobber(sceneSize: sceneSize))
            }

        case .clearing:
            if liveEnemyCount == 0 {
                phase = .done
                return Update(waveCleared: true)
            }
        }

        return Update()
    }

    private func makeRobber(sceneSize: CGSize) -> SKNode {
        if isBossWave {
            let boss = BossAirship()
            boss.targetX = sceneSize.width - 160         // where it stops and hovers
            boss.position = CGPoint(x: sceneSize.width + 140, y: sceneSize.height / 2)
            return boss
        }

        let isBlimp = Double.random(in: 0..<1) < blimpChance
        let robber: SKNode = isBlimp ? EnemyBlimp() : EnemyHelicopter()
        let margin: CGFloat = 70
        let y = CGFloat.random(in: margin...(sceneSize.height - margin))
        robber.position = CGPoint(x: sceneSize.width + 70, y: y)
        return robber
    }
}
