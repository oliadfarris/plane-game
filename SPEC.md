# Plane Game — design spec

A father-and-son arcade game for macOS. Designed by my son; we build it together.

## The idea (his words)
"At the beginning of the game I want to build the plane. Then get money — the more money I got, the more super the planes. But don't shoot the buildings, they make you lose money, and don't shoot any cars or people. You can shoot helicopters. Fly the plane and shoot the robbers and helicopters."

## Locked decisions
- View: side-scrolling. The plane flies through the sky and the screen scrolls.
- Combat: air vs air. Robbers attack in helicopters and blimps. No ground targets, no bombs.
- Lose condition: an enemy's shot hits your plane.
- Money:
  - Destroy a robber helicopter or blimp -> gain money.
  - Shoot a building, car, or person (city scenery) -> lose money.
- Upgrades: spend money between waves in a hangar to buy "super planes" (faster, tougher, more guns).

## Entities
- Player plane — moves with arrow keys/WASD, shoots forward with space. Upgrade tiers
  (Speed / Guns / Toughness) bought in the hangar; its look changes as it gets more "super."
- Robber helicopter — flies in from the right; one hit, +$10 when shot down.
- Robber blimp — bigger and slower, ~4 hits, worth more money (+$30).
- Boss airship — a giant robber every 3rd wave: lots of health, fires volleys, big payout.
- Enemy bullet / cannonball — what robbers and pirates fire; a hit costs the plane a heart.
- City scenery — buildings that scroll by. NOT robbers: shooting one costs money, but enough
  hits blows it up (and the blast can take out nearby robbers for their money).
- Backdrop — clouds, mountains, sun, scrolling ground (parallax) for the "flying" feel.
- Hard-mode area (entered through a portal): volcanoes that erupt lava (lava hit = lose a
  heart + go wobbly), a river that drags the plane down and drains a heart every 10s, and
  pirate ships that sail the river and fire cannonballs up at you.

## Controls
- Arrow keys / WASD: move the plane.
- Space: shoot (also: start at the title, take off from the hangar, restart after Game Over).
- 1 / 2 / 3: buy Speed / Guns / Toughness in the hangar.
- Esc or P: pause. (Planned — not built yet.)

## Build stages
Stage 1 — minimum fun. **Done.** Plane moves and shoots; robber helicopters fly in and
shoot back; money HUD; buildings cost money if shot; Game Over + restart.

Stage 2 — full vision. **Done.** Blimps; waves that get harder; a scrolling world
(ground, clouds, mountains, sun); hangar shop for super-plane upgrades; boss airship;
sounds (placeholder tones); title screen + saved high score.

Stage 3 — the harder area (his idea). **Done.** A portal flips the world into hard mode:
volcanoes + lava, a dangerous river, and pirate ships. Plus destructible exploding
buildings and a burning-death effect for downed enemies.

Still to do (needs his stuff): record his voice for "pew" / "cha-ching" to replace the
placeholder sounds; drop in his hand-drawn PNG art. Optional extras: pause; cars and people.

## Art & sound (his job)
He's drawing the plane (plus super-plane upgrades), a robber helicopter, a blimp, a building,
and more — and recording his voice for the sounds. Real assets drop into
`Sources/PlaneGame/Resources` under the same filenames the placeholders use (`shoot.wav`,
`money.wav`, etc.); until then the game uses simple colored shapes and generated tones.

## Changelog
(Claude Code appends completed slices here, newest last.)

- **Slice 1 — Fly the plane.** Added `PlayerPlane` (placeholder blue triangle) that
  moves with the arrow keys or WASD and is clamped inside the window. `GameScene`
  tracks held keys and drives the plane from its frame-rate-independent update loop.
- **Slice 2 — Shoot bullets.** Added `Bullet` (yellow dot) that flies right and
  removes itself off-screen. Holding **space** fires a steady stream from the
  plane's nose, paced by a fire cooldown in `GameScene`.
- **Slice 3 — Robber helicopters.** Added `EnemyHelicopter` (green box with a
  spinning rotor) that flies in from the right, `EnemySpawner` that drops one in
  at random heights/intervals, and `PhysicsCategory` for hit-detection. Bullets
  now carry physics bodies; `GameScene` is the contact delegate and pops a
  helicopter (and removes the bullet) when they touch.
- **Slice 4 — Money + HUD.** Added `HUD` showing a money counter pinned top-left.
  Each `EnemyHelicopter` carries a `moneyReward`; `GameScene` owns the money total
  and adds the reward (updating the HUD) whenever a robber is destroyed.
- **Slice 5 — The building rule.** Added `Building` (grey box with windows) as
  scenery with a static physics body, built in varying sizes. Several are placed
  by `GameScene` — some on the ground, some floating in the sky. Shooting any one
  removes the bullet, subtracts its `moneyPenalty` (clamped at $0), and flashes it
  red. They never break — they just cost money, teaching "don't shoot the buildings."
- **Slice 6 — Enemies shoot back + Game Over.** Helicopters now fire `EnemyBullet`s
  (red dots flying left) on a random timer once on screen; the player plane has a
  physics body. A robber bullet hitting the plane freezes the game and shows
  `GameOverScreen` with the final money and a "Press SPACE to play again" prompt,
  which restarts into a fresh scene. **Stage 1 complete.**

### Stage 2
- **Robber blimps (Tougher robbers, slice 1).** Added an `Enemy` protocol shared by
  helicopters and blimps so the scene moves, shoots, and pops them with one code
  path. New `EnemyBlimp` is big, slow, takes 4 hits (flashing white each time), and
  pays +$30. `EnemySpawner` now mixes in ~1-in-4 blimps and returns a generic robber.
- **Blimps fight back (Tougher robbers, slice 2).** `EnemyBullet` now takes a radius
  and speed, so each enemy makes its own via `Enemy.makeBullet()`: helicopters fire
  small fast shots, blimps lob big slow ones on a slower timer.
- **Scrolling world.** Added a flying-forward feel: `Ground` is a two-tile looping
  grass strip that scrolls left; `Building` now slides left at the ground's speed
  and recycles off-screen (plus a `Building.random` factory); `Cloud` drifts in the
  background at a slower parallax speed; `ScenerySpawner` keeps feeding new buildings
  and clouds from the right. The plane is now clamped above the ground band.
- **Waves that get harder (Tougher robbers, slice 3).** New `WaveManager` runs the
  game in waves (spawn batch → clear → rest → next), each wave bigger, faster, and
  blimp-heavier than the last. Replaces `EnemySpawner` (deleted). HUD gained a wave
  counter; `GameScene` shows a "Wave N!" banner when each wave begins.
- **Pull into the hangar (Hangar shop, slice 1).** `WaveManager` no longer auto-advances:
  it reports `waveCleared` and waits for `startNextWave()`. New `HangarScreen` overlay
  shows money + "Press SPACE to take off". `GameScene` now has a `flying/hangar/gameOver`
  state; clearing a wave freezes the world and opens the hangar, space launches the
  next wave. (Buying upgrades comes next.)
- **Buy super-plane upgrades (Hangar shop, slice 2).** New `Upgrade` enum (Speed/Guns/
  Toughness) with rising prices. `PlayerPlane` now tracks levels and derives flight
  speed, bullets-per-shot, and shields (hits remaining) from them, plus brief
  blink-invulnerability after a hit. Hangar lists upgrades (green=affordable,
  grey=too dear, gold=MAX); press 1/2/3 to buy. HUD shows shields as hearts; the
  player now loses one shield per hit instead of dying instantly.
- **One robber shoots at a time.** Removed per-enemy shoot timers (`shouldShoot`);
  `GameScene` now paces all enemy fire with a single shared timer that picks one
  on-screen robber at a time, so the screen never fills with enemy bullets.
- **Make it look super (Hangar shop, slice 3).** `PlayerPlane` now rebuilds its art
  from its upgrade levels: the hull color heats up (blue→red) with Speed, extra gun
  barrels appear with Guns, bigger flickering exhaust flames grow with Speed, and a
  pulsing shield ring shows while shields are up. Look refreshes on buy and on hit.
- **Boss airship.** New `BossAirship` (giant dark-red hull, gondola, gun ports) with
  a health bar, 40 HP, and a $200 payout. `WaveManager` makes every 3rd wave a boss
  fight (one boss, wave clears when it dies). The boss flies in, hovers/bobs, and
  fires a 3-way volley on its own timer (excluded from the one-shooter rule).
  `GameScene` shows a red "BOSS!" entrance banner and a gold "BOSS DEFEATED!" banner.
- **Fix: buildings block bullets.** A player bullet could pass through a building and
  hit a robber behind it. Collision handling now consumes a bullet on the building
  first (always blocks the shot, costs money), with a `buildingOverlapping` check to
  catch the same-frame case, plus a guard so a bullet can't be counted twice.
- **Easier tuning.** Robbers fire less often (~2.2–3.4s apart) and waves ramp more
  gently (fewer robbers/blimps, smaller speed-up per wave). Boss is weaker: 24 HP
  (was 40), slower bullets (185), and a slower volley.
- **Way easier (second pass).** Player now starts with 3 hearts and a longer safe
  blink after a hit, and shoots a bit faster. Robbers fire rarely (~3.5–5.5s) with
  slower bullets (helicopter 175, blimp 130); waves ramp very gently. Boss down to
  15 HP with slow (150) bullets and a slower volley. Shield ring now shows only when
  Toughness is bought (since base hearts are >1).
- **Easier (third pass) + calmer boss.** Player starts with 4 hearts; ordinary
  robbers fire even less (~4.5–6.5s). Boss now fires only 2 bullets per volley (was
  3) and much less often (~5–7s), so it no longer floods the screen.
- **Sounds.** First resource bundle: `Package.swift` now processes
  `Sources/PlaneGame/Resources`. Placeholder `shoot.wav` ("pew") and `money.wav`
  ("cha-ching") generated as simple tones. New `Sound` player loads them from
  `Bundle.module` (pooled for overlap, silent if missing); `GameScene` plays "pew"
  on each shot and "cha-ching" on a kill. Swap the WAVs for his voice later, same names.
- **Title screen + high score.** New `TitleScreen` ("PLANE GAME / Press SPACE to fly!")
  shown on launch with a `.title` game state; SPACE starts flying. `HighScore` saves
  the best wave reached via `UserDefaults`. `GameOverScreen` now shows money made,
  wave reached, and best wave (with a green "NEW BEST!"). Restart skips the title.
- **Clearer building penalty.** (Debugging confirmed collision routing was already
  correct — buildings never reward or get destroyed.) The confusion was that money is
  clamped at $0 and the old flash was brief. Now the building flashes a stronger, longer
  red and a floating "-$5" pops up on every building hit, so it's obvious shooting a
  building is a mistake even when you're broke.
- **Destructible exploding buildings (his design).** Buildings now have 4 HP. Each
  shot still costs $5 and flashes red; on the 4th hit the building blows up via a new
  `Explosion` (fireballs + falling debris). The blast destroys nearby robbers (not the
  boss, never the player) and pays out their money. Risk/reward: you lose money
  shooting it, but can earn it back by catching robbers in the blast.
- **Prettier backdrop.** New `Sky` (banded blue gradient + glowing sun) behind
  everything, and `Mountains` — a distant looping hill range that scrolls slowly for
  deep parallax (behind the clouds). Layering: sky -100, mountains -30, clouds -10,
  ground -5, buildings -1.
### Stage 3 — the harder area (portal)
- **Hard-mode portal (slice 1).** New `Portal` (spinning colored rings, `portal`
  physics category) floats in from the right on a timer. Flying the plane into it
  triggers `enterHardMode`: a red haze over the world and a "HARD MODE!" banner.
  Volcanoes and the river (the actual hazards) come next.
- **Volcanoes (slice 2).** In hard mode, `Volcano`s scroll in on the ground and erupt
  `LavaBlob`s (new `hazard` physics category) that arc up and fall. Lava touching the
  plane costs 2 money and triggers `PlayerPlane.wobble()` — a couple seconds of shaky,
  hard-to-steer flight. Lava never costs a heart (the river does that).
- **River (slice 3).** Entering hard mode floods the bottom with a scrolling `River`.
  Below `riverSurfaceY` the plane is "in" the river: a downward pull (`riverSink`) drags
  it toward the floor so you must hold up hard to climb out, and it drains a heart every
  10 continuous seconds (timer resets when you escape). Added a shared `floatText` helper
  (used by the "-$5" penalty and the "-1 ♥" river drain).
- **Fix: river now actually drags you down.** The plane's floor was just below the
  river surface, so there was no room to sink — it only drained hearts. In hard mode
  the play floor now drops to the riverbed (`riverBedY`), so the downward pull visibly
  drags the plane deep underwater and you must hold up hard to climb out.
- **Pirate ships + volcanoes cost hearts.** Lava now drains a heart (with the brief
  safe window) and wobbles, instead of costing money. New `PirateShip` (Enemy, but
  excluded from wave-count and the one-at-a-time robber fire) sails the river in hard
  mode, bobbing, and fires aimed `Cannonball`s (enemy-bullet category) up at the plane.
  Shoot one down for $25.
- **Burning death.** Shot-down robbers and pirate ships no longer vanish: they catch
  fire (flickering flames) and burn for ~10 seconds, tilting and dropping out of the
  sky — pirate ships sink into the river. The wreck moves to a separate `effectsLayer`
  so it stops counting as a live enemy (waves still clear). Boss still vanishes on
  defeat; explosion kills are still instant.
