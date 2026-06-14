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
- Player plane — moves with the arrow keys, shoots forward with space. Has upgrade tiers (super planes).
- Robber helicopter — flies in from the right, shoots at you. +money when destroyed.
- Robber blimp — bigger and slower, more health, worth more money.
- Enemy bullet — what robbers fire; hitting the player ends the game.
- City scenery — buildings, cars, people scrolling in the background/midground. NOT targets; shooting them costs money.
- (Stretch) Boss — a giant robber airship at the end of a level.

## Controls
- Arrow keys / WASD: move the plane.
- Space: shoot.
- Esc or P: pause.

## Build stages
Stage 1 — minimum fun (build this FIRST, get it flyable):
- Plane moves and shoots.
- Robber helicopters fly in from the right and shoot back.
- Money HUD; +money on a kill.
- One building in the scenery; -money if you shoot it.
- Game Over screen with restart when the plane is hit.

Stage 2 — full vision:
- Add blimps; more scenery (cars, people); waves that get harder.
- Hangar / shop between waves: buy super planes with money.
- Title screen; sounds (his voice for "pew" and "cha-ching"); high score.
- Boss fight.

## Art (his job)
He is drawing: the plane plus 2–3 super-plane upgrades, a robber helicopter, a robber blimp, a building, a car, and a person. Hand-drawn PNGs with transparent backgrounds drop into `Resources/` later. Until then, the game uses simple colored placeholder shapes.

## Changelog
(Claude Code appends completed slices here, newest last.)
