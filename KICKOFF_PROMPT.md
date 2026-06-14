You are helping me and my young son build his first video game on macOS. He designed it; I'm the engineer pairing with him. Treat his vision as the source of truth and keep the code clear enough that a curious kid can read it with me.

Read `SPEC.md` (the game design) and `CLAUDE.md` (the build conventions) before writing any code. The project is already scaffolded as a SwiftPM executable that opens a window — confirm `swift run` shows the placeholder window before you change anything.

Constraints (do not deviate without asking):
- Stack: Swift + SpriteKit, macOS only. SwiftPM executable, NO Xcode project — everything stays as plain .swift files so we can edit them together. `swift run` must succeed and launch the game after every change you make.
- Programmatic SpriteKit only (no .sks files, no storyboards).
- Placeholder-art-first: build with simple colored shapes (SKShapeNode / solid-color SKSpriteNode) so the game is playable before we have drawings. We'll swap in his hand-drawn PNGs later from a Resources bundle.
- One responsibility per file (GameScene, PlayerPlane, EnemySpawner, Bullet, HUD, ...). Small files, plain names, light comments explaining the "why."

Workflow:
1. First, restate the Stage 1 "minimum fun" goal from SPEC.md in your own words and break it into 4–6 small vertical slices, each ending with the game still running via `swift run`. Show me the slice list and wait for my go-ahead.
2. Then implement one slice at a time. After each slice, tell me exactly what to press to see it work, and stop so we can try it together before moving on.
3. Append each completed slice to the Changelog at the bottom of SPEC.md.

Stage 1 definition of done (from the spec): a plane I control with the arrow keys, space to shoot, robber helicopters that fly in from the right and shoot back, money that goes UP when I destroy an enemy and shows on a HUD, at least one background building that costs money if I shoot it, and a Game Over screen with restart when an enemy bullet hits me.

Start with step 1: the slice plan. Don't write game code yet.
