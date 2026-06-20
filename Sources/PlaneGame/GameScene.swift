import AppKit
import SpriteKit

final class GameScene: SKScene, SKPhysicsContactDelegate {
    private let player = PlayerPlane()
    private let waveManager = WaveManager()
    private let scenerySpawner = ScenerySpawner()
    private let hud = HUD()

    // Burning wrecks of killed enemies live here so they keep burning without
    // still counting as live enemies (which would block a wave from clearing).
    private let effectsLayer = SKNode()

    // The grassy strip along the bottom; the plane never flies below its top.
    private let groundHeight: CGFloat = 64
    private var ground: Ground!
    private var mountains: Mountains!

    // The area the plane is allowed to fly in. Normally it stops at the grass;
    // in hard mode the bottom is water, so it can sink down to the riverbed.
    private var playBounds: CGRect {
        let floor = hardMode ? riverBedY : groundHeight
        return CGRect(x: frame.minX, y: floor, width: frame.width, height: frame.height - floor)
    }

    // How much money the player has. Goes up for a robber, down for a building.
    private var money = 0

    // The game is always in one of these. The world only moves while flying.
    private enum State { case title, flying, hangar, gameOver }
    private var state: State = .title

    // After a Game Over we jump straight back into flying instead of the title.
    var skipTitle = false

    // Which movement keys are held right now. We add on key-down and remove on
    // key-up so holding an arrow keeps the plane moving smoothly.
    private var pressedKeys: Set<MoveDirection> = []

    // Used to figure out how much time passed between frames.
    private var lastUpdateTime: TimeInterval = 0

    // Shooting: space holds down to fire. We wait `fireInterval` seconds
    // between shots so holding space gives a steady stream, not a flood.
    private var isFiring = false
    private var fireCooldown: TimeInterval = 0
    private let fireInterval: TimeInterval = 0.18
    private let spaceKeyCode: UInt16 = 49

    // Enemy shooting: only one robber fires at a time, paced by this timer.
    private var enemyFireTimer: TimeInterval = 3.5

    // The boss fires its volley on its own, slower timer.
    private var bossFireTimer: TimeInterval = 4.5

    // The harder area: a portal floats in now and then; flying into it turns the
    // world dangerous (volcanoes and a river).
    private var hardMode = false
    private var portalTimer: TimeInterval = 10
    private var volcanoTimer: TimeInterval = 2

    // The river along the bottom of the harder area. Below this height the plane
    // is "in" the river: it gets dragged down and loses a heart every 10 seconds.
    private let riverSurfaceY: CGFloat = 150
    private let riverBedY: CGFloat = 22    // how deep the plane can be dragged
    private let riverSink: CGFloat = 170   // downward pull while in the water
    private var river: River?
    private var riverTime: TimeInterval = 0
    private var inRiver = false

    // Pirate ships sail the river and fire cannonballs up at you.
    private var pirateTimer: TimeInterval = 4
    private var pirateFireTimer: TimeInterval = 2.5

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.53, green: 0.81, blue: 0.92, alpha: 1) // sky blue (fallback)

        // A pretty gradient sky with a sun, far behind everything.
        let sky = Sky(size: size)
        sky.zPosition = -100
        addChild(sky)

        effectsLayer.zPosition = 4
        addChild(effectsLayer)

        // Get the sound effects ready so they play without a hiccup.
        Sound.shared.load("shoot")
        Sound.shared.load("money")

        // No falling — we move everything ourselves. Tell SpriteKit to report
        // touches to us so we can pop helicopters that get shot.
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        // Faraway mountains along the horizon (behind the clouds).
        mountains = Mountains(sceneWidth: size.width, baseY: groundHeight - 20)
        mountains.zPosition = -30
        addChild(mountains)

        // The scrolling ground, then some buildings and clouds to start with so
        // the world isn't empty before the spawner gets going.
        ground = Ground(sceneWidth: size.width, height: groundHeight)
        ground.zPosition = -5
        addChild(ground)
        seedScenery()

        player.position = CGPoint(x: 120, y: size.height / 2)
        addChild(player)

        // Keep the HUD pinned to the top-left, on top of everything else.
        hud.position = CGPoint(x: 16, y: size.height - 16)
        hud.zPosition = 100
        addChild(hud)
        hud.showMoney(money)
        hud.showShields(player.hitsRemaining)

        if skipTitle {
            startFlying()           // restarted from a Game Over
        } else {
            state = .title          // first launch — show the title screen
            let screen = TitleScreen(bestWave: HighScore.bestWave, sceneSize: size)
            screen.name = "title"
            screen.zPosition = 200
            addChild(screen)
        }
    }

    /// Leave the title and launch the first wave.
    private func startFlying() {
        childNode(withName: "title")?.removeFromParent()
        state = .flying
        announceWave(waveManager.startNextWave())
    }

    // MARK: - Keyboard

    override func keyDown(with event: NSEvent) {
        switch state {
        case .title:
            // Space starts flying.
            if event.keyCode == spaceKeyCode { startFlying() }
            return

        case .gameOver:
            // Space starts a fresh game.
            if event.keyCode == spaceKeyCode { restart() }
            return

        case .hangar:
            if event.keyCode == spaceKeyCode {
                takeOff()
            } else if let upgrade = upgrade(forKeyCode: event.keyCode) {
                buy(upgrade)
            }
            return

        case .flying:
            if let direction = MoveDirection(keyCode: event.keyCode) {
                pressedKeys.insert(direction)
            }
            if event.keyCode == spaceKeyCode {
                isFiring = true
            }
            // We don't call super, so the system doesn't "beep" at keys we use.
        }
    }

    override func keyUp(with event: NSEvent) {
        if let direction = MoveDirection(keyCode: event.keyCode) {
            pressedKeys.remove(direction)
        }
        if event.keyCode == spaceKeyCode {
            isFiring = false
        }
    }

    /// Fill the screen with starting scenery so we're already flying over a city
    /// when the game opens. After this, the spawner keeps new scenery coming.
    private func seedScenery() {
        for x in stride(from: 220, through: size.width, by: 300) {
            let building = Building.random(groundTop: groundHeight, sceneHeight: size.height)
            building.position.x = x
            building.zPosition = -1  // behind the planes and bullets
            addChild(building)
        }
        for _ in 0..<3 {
            let cloud = Cloud(speed: CGFloat.random(in: 35...55))
            cloud.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                     y: CGFloat.random(in: size.height * 0.55 ... size.height * 0.92))
            cloud.zPosition = -10
            cloud.setScale(CGFloat.random(in: 0.8...1.4))
            addChild(cloud)
        }
    }

    /// Fire from the plane's nose. With the Guns upgrade it shoots several
    /// bullets at once, spread out a little above and below.
    private func fire() {
        let count = player.bulletsPerShot
        let spacing: CGFloat = 16
        let firstOffset = -CGFloat(count - 1) / 2 * spacing  // center the spread
        for index in 0..<count {
            let bullet = Bullet()
            bullet.position = CGPoint(x: player.position.x + 24,
                                      y: player.position.y + firstOffset + CGFloat(index) * spacing)
            addChild(bullet)
        }
        Sound.shared.play("shoot")   // pew!
    }

    // MARK: - Game loop

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let deltaTime = currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        // The world only moves while flying — it freezes in the hangar and on
        // the Game Over screen.
        guard state == .flying else { return }

        // Scroll the world to the left so it feels like we're flying forward.
        mountains.update(deltaTime: deltaTime)
        ground.update(deltaTime: deltaTime)
        for newScenery in scenerySpawner.update(deltaTime: deltaTime, sceneSize: size, groundTop: groundHeight) {
            addChild(newScenery)
        }
        for case let cloud as Cloud in children {
            cloud.update(deltaTime: deltaTime, leftEdge: frame.minX)
        }
        for case let building as Building in children {
            building.update(deltaTime: deltaTime, leftEdge: frame.minX)
        }

        player.update(deltaTime: deltaTime, pressedKeys: pressedKeys, bounds: playBounds)

        // Fire a bullet when space is held and enough time has passed.
        fireCooldown -= deltaTime
        if isFiring && fireCooldown <= 0 {
            fire()
            fireCooldown = fireInterval
        }

        // Move every bullet, letting each remove itself off-screen.
        for case let bullet as Bullet in children {
            bullet.update(deltaTime: deltaTime, rightEdge: frame.maxX)
        }

        // Run the waves: maybe spawn the next robber, announce a new wave.
        // Pirate ships don't count — they come from the river, not the waves.
        let liveEnemyCount = children.filter { $0 is Enemy && !($0 is PirateShip) }.count
        let waveUpdate = waveManager.update(deltaTime: deltaTime,
                                            liveEnemyCount: liveEnemyCount,
                                            sceneSize: size)
        if let robber = waveUpdate.robberToAdd {
            addChild(robber)
        }
        if waveUpdate.waveCleared {
            enterHangar()
        }

        // Drift the robbers left.
        for case let enemy as Enemy in children {
            enemy.update(deltaTime: deltaTime, leftEdge: frame.minX)
        }

        // Only one ordinary robber shoots at a time; the boss shoots on its own.
        fireOneEnemyIfReady(deltaTime: deltaTime)
        fireBossIfReady(deltaTime: deltaTime)

        // Move every enemy bullet, letting each remove itself off-screen.
        for case let enemyBullet as EnemyBullet in children {
            enemyBullet.update(deltaTime: deltaTime, leftEdge: frame.minX)
        }

        // Float a portal in now and then (until you've entered the harder area).
        if !hardMode {
            portalTimer -= deltaTime
            let portalAlready = children.contains { $0 is Portal }
            if portalTimer <= 0 && !portalAlready {
                spawnPortal()
                portalTimer = TimeInterval.random(in: 14...22)
            }
        }
        for case let portal as Portal in children {
            portal.update(deltaTime: deltaTime, leftEdge: frame.minX)
        }

        // In the harder area, volcanoes rise up and spit lava.
        if hardMode {
            volcanoTimer -= deltaTime
            if volcanoTimer <= 0 {
                spawnVolcano()
                volcanoTimer = TimeInterval.random(in: 3.5...6.5)
            }
        }
        for case let volcano as Volcano in children where volcano.update(deltaTime: deltaTime, leftEdge: frame.minX) {
            eruptLava(from: volcano)
        }

        if hardMode {
            updateRiver(deltaTime: deltaTime)

            // Pirate ships sail in and fire cannonballs up at the plane.
            pirateTimer -= deltaTime
            if pirateTimer <= 0 {
                spawnPirate()
                pirateTimer = TimeInterval.random(in: 6...10)
            }
            firePirateIfReady(deltaTime: deltaTime)
        }
    }

    private func spawnPirate() {
        let ship = PirateShip()
        // Sit the hull down in the water so it clearly belongs to the river.
        ship.position = CGPoint(x: size.width + 70, y: riverSurfaceY - 22)
        ship.zPosition = 0
        addChild(ship)
    }

    /// Every so often one pirate ship on screen fires a cannonball at the plane.
    private func firePirateIfReady(deltaTime: TimeInterval) {
        let ships = children.compactMap { $0 as? PirateShip }.filter { $0.position.x < size.width - 20 }
        guard !ships.isEmpty else { return }

        pirateFireTimer -= deltaTime
        guard pirateFireTimer <= 0 else { return }
        pirateFireTimer = TimeInterval.random(in: 2.0...3.5)

        guard let ship = ships.randomElement() else { return }
        let start = CGPoint(x: ship.position.x, y: ship.position.y + 36)  // out of the deck
        let ball = Cannonball()
        ball.position = start
        ball.zPosition = 4
        addChild(ball)
        ball.launch(from: start, toward: player.position)
    }

    /// Flow the river, and if the plane has dipped into it, drag it down and
    /// drain a heart every 10 seconds it stays.
    private func updateRiver(deltaTime: TimeInterval) {
        river?.update(deltaTime: deltaTime)

        let nowInRiver = player.position.y < riverSurfaceY
        if nowInRiver {
            if !inRiver {
                floatText("River! Climb up!", color: SKColor(red: 0.6, green: 0.95, blue: 1.0, alpha: 1),
                          at: CGPoint(x: player.position.x, y: riverSurfaceY + 24))
            }

            // Drag the plane down — you have to hold UP hard to climb out.
            player.position.y -= riverSink * CGFloat(deltaTime)
            let floor = riverBedY + 24   // matches the plane's clamp in hard mode
            if player.position.y < floor { player.position.y = floor }

            riverTime += deltaTime
            if riverTime >= 10 {
                riverTime -= 10
                floatText("-1 ♥", color: SKColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1), at: player.position)
                if player.drainHeart() {
                    triggerGameOver()
                } else {
                    hud.showShields(player.hitsRemaining)
                }
            }
        } else {
            riverTime = 0   // climbing out resets the timer
        }
        inRiver = nowInRiver
    }

    private func spawnVolcano() {
        let volcano = Volcano()
        volcano.position = CGPoint(x: size.width + 60, y: groundHeight)  // base on the ground
        volcano.zPosition = -1
        addChild(volcano)
    }

    /// Spit a few lava blobs up out of a volcano's crater.
    private func eruptLava(from volcano: Volcano) {
        for _ in 0..<Int.random(in: 1...3) {
            let lava = LavaBlob()
            lava.position = volcano.craterPoint
            lava.zPosition = 3
            addChild(lava)
            lava.erupt(drift: CGFloat.random(in: -70...70))
        }
    }

    /// Float a portal in from the right at a flyable height.
    private func spawnPortal() {
        let portal = Portal()
        portal.position = CGPoint(x: size.width + 60,
                                  y: CGFloat.random(in: size.height * 0.4 ... size.height * 0.8))
        portal.zPosition = 1
        addChild(portal)
    }

    /// Fly into the portal — the world becomes the harder area.
    private func enterHardMode() {
        guard !hardMode else { return }
        hardMode = true

        for case let portal as Portal in children { portal.removeFromParent() }

        // Flood the bottom with a river.
        let river = River(sceneWidth: size.width, surfaceY: riverSurfaceY)
        river.zPosition = -4   // over the grass, behind the buildings
        addChild(river)
        self.river = river

        // A scary red haze over the whole world.
        let tint = SKShapeNode(rectOf: size)
        tint.fillColor = SKColor(red: 0.85, green: 0.1, blue: 0.05, alpha: 0.16)
        tint.strokeColor = .clear
        tint.position = CGPoint(x: size.width / 2, y: size.height / 2)
        tint.zPosition = 60
        tint.name = "hardTint"
        addChild(tint)

        showBanner("HARD MODE!", color: SKColor(red: 1.0, green: 0.3, blue: 0.2, alpha: 1))
    }

    /// Every so often, pick one robber that's on screen and let it shoot — so
    /// only a single robber ever fires at a time.
    private func fireOneEnemyIfReady(deltaTime: TimeInterval) {
        enemyFireTimer -= deltaTime
        guard enemyFireTimer <= 0 else { return }

        let onScreen = children
            .compactMap { $0 as? Enemy }
            .filter { !($0 is BossAirship) && !($0 is PirateShip) && $0.position.x < size.width - 20 }

        guard let shooter = onScreen.randomElement() else {
            enemyFireTimer = 0.3   // nobody to shoot yet; check again soon
            return
        }

        fireEnemyBullet(from: shooter)
        enemyFireTimer = TimeInterval.random(in: 4.5...6.5)
    }

    /// The boss fires a spread of three bullets (high, middle, low) on its own
    /// timer — only while it's on screen.
    private func fireBossIfReady(deltaTime: TimeInterval) {
        guard let boss = children.compactMap({ $0 as? BossAirship })
            .first(where: { $0.position.x < size.width }) else { return }

        bossFireTimer -= deltaTime
        guard bossFireTimer <= 0 else { return }
        bossFireTimer = TimeInterval.random(in: 5.0...7.0)

        let muzzleX = boss.position.x - BossAirship.bodySize.width / 2
        for dy in [-60, 60] {
            let bullet = boss.makeBullet()
            bullet.position = CGPoint(x: muzzleX, y: boss.position.y + CGFloat(dy))
            addChild(bullet)
        }
    }

    /// Make a robber bullet at the enemy's front and send it toward the player.
    private func fireEnemyBullet(from enemy: any Enemy) {
        let bullet = enemy.makeBullet()
        bullet.position = CGPoint(x: enemy.position.x - 30, y: enemy.position.y)
        addChild(bullet)
    }

    // MARK: - Collisions

    /// Pop a red "-$5" that floats up and fades, so shooting a building is clearly
    /// a mistake even when you have no money to actually lose.
    private func showPenalty(_ amount: Int, at point: CGPoint) {
        floatText("-$\(amount)", color: SKColor(red: 1.0, green: 0.3, blue: 0.25, alpha: 1), at: point)
    }

    /// A bit of text that floats upward and fades — used for "-$5", "-1 ♥", etc.
    private func floatText(_ text: String, color: SKColor, at point: CGPoint) {
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = text
        label.fontSize = 26
        label.fontColor = color
        label.position = point
        label.zPosition = 120
        addChild(label)
        label.run(.sequence([
            .group([.moveBy(x: 0, y: 40, duration: 0.6), .fadeOut(withDuration: 0.6)]),
            .removeFromParent(),
        ]))
    }

    /// Set a killed enemy on fire and let it burn for about ten seconds before it
    /// disappears. It drops out of the sky (or sinks into the river) as it burns.
    /// The wreck moves to the effects layer so it no longer counts as a live enemy.
    private func startBurning(_ enemy: SKNode, sink: Bool) {
        enemy.physicsBody = nil          // no more collisions — it's done for
        enemy.removeFromParent()
        effectsLayer.addChild(enemy)     // same scene coordinates, just a different parent

        addFlames(to: enemy)

        // Drift down (sink slowly into the water, or fall faster from the sky)
        // and tilt over the ten seconds.
        let drop: CGFloat = sink ? -110 : -260
        let fall = SKAction.moveBy(x: -40, y: drop, duration: 10)
        fall.timingMode = .easeIn
        enemy.run(fall)
        enemy.run(.rotate(byAngle: sink ? -0.5 : -1.2, duration: 10))

        // Burn, then fade away.
        enemy.run(.sequence([
            .wait(forDuration: 9.0),
            .fadeOut(withDuration: 1.0),
            .removeFromParent(),
        ]))
    }

    /// Stick a handful of flickering flames onto a node.
    private func addFlames(to node: SKNode) {
        let fireColors: [SKColor] = [
            .orange, .yellow,
            SKColor(red: 1.0, green: 0.4, blue: 0.1, alpha: 1),
        ]
        for _ in 0..<6 {
            let flame = SKShapeNode(circleOfRadius: CGFloat.random(in: 6...12))
            flame.fillColor = fireColors.randomElement()!
            flame.strokeColor = .clear
            flame.position = CGPoint(x: CGFloat.random(in: -30...30), y: CGFloat.random(in: -14...26))
            flame.zPosition = 10
            node.addChild(flame)
            flame.run(.repeatForever(.sequence([
                .group([.scale(to: 1.4, duration: 0.2), .fadeAlpha(to: 0.4, duration: 0.2)]),
                .group([.scale(to: 0.7, duration: 0.2), .fadeAlpha(to: 1.0, duration: 0.2)]),
            ])))
        }
    }

    /// Blow up a building: show a fiery explosion, then destroy any robbers
    /// caught in the blast (paying out their money). The boss is too big to be
    /// caught, and your plane is never hurt by it.
    private func blowUpBuilding(_ building: Building) {
        let explosion = Explosion(size: building.size)
        explosion.position = building.position
        explosion.zPosition = 5
        addChild(explosion)

        // Anything within this distance of the building's center gets caught.
        let blastRadius = max(building.size.width, building.size.height) * 0.7 + 70

        for case let enemy as Enemy in children where !(enemy is BossAirship) {
            let dx = enemy.position.x - building.position.x
            let dy = enemy.position.y - building.position.y
            if dx * dx + dy * dy <= blastRadius * blastRadius {
                money += enemy.moneyReward   // caught in the blast — cha-ching!
                Sound.shared.play("money")
                enemy.removeFromParent()
            }
        }
        hud.showMoney(money)

        building.removeFromParent()
    }

    /// The building a bullet is sitting on top of, if any — used so a building
    /// blocks a shot even when the physics engine reports the robber-behind-it
    /// first.
    private func buildingOverlapping(_ bullet: SKNode) -> Building? {
        let bulletFrame = bullet.calculateAccumulatedFrame()
        for case let building as Building in children
        where building.calculateAccumulatedFrame().intersects(bulletFrame) {
            return building
        }
        return nil
    }

    func didBegin(_ contact: SKPhysicsContact) {
        let bodies = [contact.bodyA, contact.bodyB]

        // A player bullet hit something.
        if let bulletBody = bodies.first(where: { $0.categoryBitMask == PhysicsCategory.playerBullet }) {
            // If the bullet was already used up this frame (it can touch a
            // building and an enemy at the same instant), ignore this contact.
            guard let bullet = bulletBody.node, bullet.parent != nil else { return }

            // A building always blocks the shot — even when a robber is right
            // behind it. You can't shoot through buildings, and it costs money.
            let contactBuilding = bodies.first(where: { $0.categoryBitMask == PhysicsCategory.building })?.node as? Building
            if let building = contactBuilding ?? buildingOverlapping(bullet) {
                bullet.removeFromParent()
                money = max(0, money - building.moneyPenalty)  // shooting it always costs money
                hud.showMoney(money)
                showPenalty(building.moneyPenalty, at: bullet.position)
                if building.takeHit() {
                    blowUpBuilding(building)   // it caught fire and fell apart!
                } else {
                    building.flashHit()
                }
                return
            }

            // Otherwise it hit a robber. Tough enemies (blimps, boss) take several
            // hits; we only pay out on the hit that actually destroys it.
            if let enemy = bodies.first(where: { $0.categoryBitMask == PhysicsCategory.enemy })?.node as? Enemy {
                bullet.removeFromParent()
                if enemy.takeHit() {
                    money += enemy.moneyReward   // cha-ching!
                    hud.showMoney(money)
                    Sound.shared.play("money")
                    if enemy is BossAirship {
                        showBanner("BOSS DEFEATED!", color: SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1))
                        enemy.removeFromParent()
                    } else {
                        // Robbers and pirate ships catch fire and burn; ships sink.
                        startBurning(enemy, sink: enemy is PirateShip)
                    }
                }
            }
            return
        }

        // A robber bullet hit the player: lose a shield. If that was the last
        // one, the game is over.
        if bodies.contains(where: { $0.categoryBitMask == PhysicsCategory.player }),
           let enemyBulletBody = bodies.first(where: { $0.categoryBitMask == PhysicsCategory.enemyBullet }) {
            enemyBulletBody.node?.removeFromParent()
            if player.takeDamage() {
                triggerGameOver()
            } else {
                hud.showShields(player.hitsRemaining)
            }
        }

        // The plane flew into a portal: enter the harder area.
        if bodies.contains(where: { $0.categoryBitMask == PhysicsCategory.player }),
           let portalBody = bodies.first(where: { $0.categoryBitMask == PhysicsCategory.portal }) {
            portalBody.node?.removeFromParent()
            enterHardMode()
        }

        // Lava (or another hazard) touched the plane: lose a heart and go wobbly.
        if bodies.contains(where: { $0.categoryBitMask == PhysicsCategory.player }),
           let hazardBody = bodies.first(where: { $0.categoryBitMask == PhysicsCategory.hazard }) {
            let hitPoint = hazardBody.node?.position ?? player.position
            hazardBody.node?.removeFromParent()
            if !player.isInvulnerable {
                floatText("-1 ♥", color: SKColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1), at: hitPoint)
                player.wobble()
                if player.takeDamage() {
                    triggerGameOver()
                } else {
                    hud.showShields(player.hitsRemaining)
                }
            }
        }
    }

    /// Flash a big message in the middle of the screen for a moment.
    private func showBanner(_ text: String, color: SKColor = .white) {
        let banner = SKLabelNode(fontNamed: "Menlo-Bold")
        banner.text = text
        banner.fontSize = 60
        banner.fontColor = color
        banner.position = CGPoint(x: size.width / 2, y: size.height / 2 + 70)
        banner.zPosition = 150
        banner.alpha = 0
        addChild(banner)
        banner.run(.sequence([
            .fadeIn(withDuration: 0.3),
            .wait(forDuration: 1.2),
            .fadeOut(withDuration: 0.5),
            .removeFromParent(),
        ]))
    }

    /// Announce a wave — a red "BOSS!" if it's a boss fight, otherwise "Wave N!".
    private func announceWave(_ wave: Int) {
        hud.showWave(wave)
        if waveManager.isBossWave {
            showBanner("BOSS!", color: SKColor(red: 0.95, green: 0.25, blue: 0.2, alpha: 1))
        } else {
            showBanner("Wave \(wave)!")
        }
    }

    // MARK: - Hangar (between waves)

    /// Wave cleared — pull into the hangar and wait for the player to take off.
    private func enterHangar() {
        state = .hangar
        isFiring = false
        pressedKeys.removeAll()
        showHangar()
    }

    /// (Re)build the hangar overlay so it always shows the latest money/levels.
    private func showHangar() {
        childNode(withName: "hangar")?.removeFromParent()
        let screen = HangarScreen(money: money, nextWave: waveManager.wave + 1,
                                  player: player, sceneSize: size)
        screen.name = "hangar"
        screen.zPosition = 200
        addChild(screen)
    }

    /// Try to buy one level of an upgrade. Only works if it isn't maxed out and
    /// you have enough money.
    private func buy(_ upgrade: Upgrade) {
        let level = player.level(of: upgrade)
        guard level < upgrade.maxLevel else { return }

        let price = upgrade.price(currentLevel: level)
        guard money >= price else { return }

        money -= price
        player.buy(upgrade)

        hud.showMoney(money)
        hud.showShields(player.hitsRemaining)
        showHangar()   // refresh the prices/levels on screen
    }

    /// Leave the hangar and launch the next wave.
    private func takeOff() {
        childNode(withName: "hangar")?.removeFromParent()
        state = .flying

        let nextWave = waveManager.startNextWave()
        announceWave(nextWave)
    }

    /// Which upgrade a number key buys (1, 2, 3).
    private func upgrade(forKeyCode code: UInt16) -> Upgrade? {
        switch code {
        case 18: return .speed       // 1
        case 19: return .guns        // 2
        case 20: return .toughness   // 3
        default: return nil
        }
    }

    // MARK: - Game over / restart

    private func triggerGameOver() {
        guard state != .gameOver else { return }
        state = .gameOver
        isFiring = false

        let waveReached = waveManager.wave
        let isNewBest = HighScore.record(wave: waveReached)

        let screen = GameOverScreen(money: money, waveReached: waveReached,
                                    bestWave: HighScore.bestWave, isNewBest: isNewBest,
                                    sceneSize: size)
        screen.zPosition = 200
        addChild(screen)
    }

    /// Start over by showing a brand-new scene, straight into flying.
    private func restart() {
        let fresh = GameScene(size: size)
        fresh.scaleMode = scaleMode
        fresh.skipTitle = true
        view?.presentScene(fresh, transition: .fade(withDuration: 0.4))
    }
}
