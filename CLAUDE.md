# CLAUDE.md — build conventions for the plane game

## What this is
A father + son macOS arcade game. Code clarity matters: my kid reads it with me. Favor plain names and short files over cleverness. He designs the game; treat his vision as the source of truth.

## Stack (do not change without asking)
- Swift + SpriteKit, macOS only.
- SwiftPM executable package. NO Xcode project, NO .sks scene files, NO storyboards.
- Programmatic SpriteKit (build nodes in code).
- Run with `swift run`. This must keep working after every change.

## Conventions
- One responsibility per file. Examples that exist today: `GameScene`, `PlayerPlane`,
  `WaveManager`, `EnemyHelicopter`, `EnemyBlimp`, `BossAirship`, `PirateShip`, `Bullet`,
  `HUD`, `HangarScreen`, `Sky`, `Mountains`, `River`, `Volcano`, `Sound`.
- Keep files short. Comment the "why," not the obvious.
- Placeholder-first: use `SKShapeNode` / solid-color sprites (and simple generated
  tones for sounds) until real hand-drawn PNGs / recorded voice clips land. Swap real
  assets in under the same filenames so no code changes are needed.
- Small, frequent git commits — one per working slice. Never leave the build broken.
- After each working slice, append a one-line entry to the Changelog at the bottom of `SPEC.md`.
- macOS only — do not add iOS/UIKit code.

## Code patterns to match
- **Game loop drives everything.** Each moving thing is an `SKNode` subclass with an
  `update(deltaTime:...)` that `GameScene.update(_:)` calls each frame. Nodes remove
  themselves once off-screen. Movement is frame-rate-independent (`distance = speed * dt`).
- **Enemies** conform to the `Enemy` protocol (`moneyReward`, `update`, `makeBullet`,
  `takeHit`). `GameScene` paces firing centrally (one ordinary robber at a time; boss
  and pirates fire on their own timers).
- **Collisions** use bit masks in `PhysicsCategory.swift`; all contacts are handled in
  one place: `GameScene.didBegin(_:)`. Bodies are dynamic + gravity-free; we move nodes
  ourselves and set `collisionBitMask = .none` (contacts only, no physics shoving).
- **Parallax depth** via `zPosition`: sky -100, mountains -30, clouds -10, ground -5,
  buildings -1, gameplay 0, effects/wrecks 4, HUD 100, overlays/banners 150–200.
- **Game state** is a `State` enum in `GameScene` (`title`, `flying`, `hangar`, `gameOver`);
  the world only advances while `flying`.

## Sounds & resources
- Audio lives in `Sources/PlaneGame/Resources` and is wired through the SwiftPM resource
  bundle (`Package.swift` has `resources: [.process("Resources")]`).
- `Sound.shared.load(_:)` / `.play(_:)` load clips from `Bundle.module` and stay silent
  if a file is missing. Current placeholders: `shoot.wav`, `money.wav`.
- PNG art, when it arrives, goes in the same `Sources/PlaneGame/Resources` folder.

## Layout
```
Package.swift
Sources/PlaneGame/            all .swift game code
Sources/PlaneGame/Resources/  bundled assets (sounds now; PNGs later)
art/                          scratch space for drawings, not built
SPEC.md                       the design + changelog
```
