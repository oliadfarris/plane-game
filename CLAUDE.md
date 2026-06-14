# CLAUDE.md — build conventions for the plane game

## What this is
A father + son macOS arcade game. Code clarity matters: my kid reads it with me. Favor plain names and short files over cleverness.

## Stack (do not change without asking)
- Swift + SpriteKit, macOS only.
- SwiftPM executable package. NO Xcode project, NO .sks scene files, NO storyboards.
- Programmatic SpriteKit (build nodes in code).
- Run with `swift run`. This must keep working after every change.

## Conventions
- One responsibility per file: GameScene, PlayerPlane, EnemySpawner, EnemyHelicopter, Bullet, HUD, and so on.
- Keep files short. Comment the "why," not the obvious.
- Placeholder-art-first: use SKShapeNode or solid-color sprites until real PNG art lands in `Resources/`.
- Wire real art through a SwiftPM resource bundle (`Bundle.module`) only when the first PNG exists; add `resources: [.process("Resources")]` to the target then.
- Small, frequent git commits — one per working slice. Never leave the build broken.
- macOS only — do not add iOS/UIKit code.

## Layout
```
Package.swift
Sources/PlaneGame/    all .swift game code
Resources/            his PNG sprites (added later)
art/                  scratch space for drawings, not built
SPEC.md               the design + changelog
```
