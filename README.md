# SILVER CLASH

A cartoon-style, **offline-first** village strategy prototype for Android, built with Godot 4.

## Current prototype
- Village overview with Town Hall, Gold Mine, Wood Camp, Barracks, Archer Tower and Farm.
- Gold, wood, stone and food resource counters.
- Build offline village Walls (80 wood + 30 stone) and Traps (100 wood + 60 gold), then tap an empty village tile to place them. Placed wall/trap coordinates and remaining ready inventory are saved locally; occupied building/defense tiles cannot be reused. Launch **TEST VILLAGE DEFENSE** for a separate 5×5 offline simulation: four raiders advance toward the HQ, walls redirect/block their route, traps deal one-use damage, and the Archer Tower automatically targets the nearest raider. Turn-by-turn results show remaining raiders, HQ health and breaches.
- Building upgrades with resource costs and real-time upgrade timers.
- A 3×3 touch-friendly village grid with movable buildings and occupied-tile protection.
- Three troop classes: Swordsman, Archer and Giant, with different training costs and combat strength.
- Upgrade Swordsmen, Archers and Giants independently up to level 5. Each level costs gold, wood and food, increases troop HP by 15% and attack damage by 20%, and is saved locally.
- Recruit a unique Guardian hero with village resources, upgrade the hero up to level 5, and deploy the hero once per raid. The Guardian has level-scaled HP and damage; the one-use Rally skill restores 35% HP to all deployed troops.
- Prepare and store offline Healing and Fireball spells using village resources. Each spell can be used once per raid: Healing restores up to 40% HP to all deployed troops; Fireball deals 45 damage to each enemy defender and 35 damage to the defense tower. Spell inventory persists locally.
- Ten-stage offline campaign with locally saved progress. Clear a stage to unlock the next; enemy defender count, HP, tower strength, HQ HP and incoming damage scale upward. Higher stages grant larger resource rewards, and unlocked stages can be replayed.
- Local save data for resources, army, building levels, positions and upgrade timers.
- Passive resource production and capped offline production (up to 8 hours).
- A 5×5 tactical offline raid board with enemy HQ and a destructible defense tower, both with hit points.
- Select Swordsmen, Archers or Giants and deploy them on the bottom two rows.
- Advance turns to move troops toward the defense tower; units attack it when they reach the front line, then advance toward and attack the HQ after the tower falls.
- Troops that reach the tower or HQ trigger a brief animated impact marker on the target tile; attacking units remain on the battlefield after dealing damage.
- Destroying the defense tower or enemy HQ triggers a brief screen shake, expanding explosion marker and flying debris particles.
- Enemy Archer Tower fires back each turn while standing, dealing level-scaled damage to the foremost deployed unit. Compact 10-step health bars show remaining HP for troops, the tower and HQ; troop labels change from normal to warning red as health falls. A short animated arrow projectile now travels from the enemy tower to its selected target when the tower attacks. Troops that change grid cells also receive a brief animated movement marker across the board. Swordsmen, Archers and Giants have different hit points; defeated units are permanently lost, while surviving deployed units return after the raid.
- End a raid to calculate victory, stars, loot and troop losses; retreat returns deployed troops.
- AI defense strength scales with Town Hall and Archer Tower levels, with randomized variation.
- Raid target focus controls let the player choose Auto, Defenders, Tower or HQ before advancing turns. HQ focus still destroys the tower first because it blocks access to the HQ.
- Enemy troops now defend each raid: an Archer and a Swordsman appear in the upper battlefield with separate HP bars. Enemy Swordsmen advance toward the nearest player troop and attack at close range; enemy Archers approach until they can shoot from up to two tiles away. Both avoid the HQ, tower and occupied tiles, and their moves receive a short animation. Player Archers can attack defenders from two tiles away; Swordsmen and Giants attack adjacent defenders. Defeated defenders are removed and counted in the raid report.

## Offline design
Core gameplay does not require an account, internet connection, matchmaking or a remote server. Save data is stored locally in Godot's user:// storage. Cloud sync and online multiplayer are not part of the current plan.

## Open the project
1. Install Godot 4.
2. Download this repository as a ZIP and extract it.
3. In Godot, choose Import and select project.godot.
4. Open the project and press F6 or F5 to run.

## Android
This repository currently contains Godot source code, **not a built APK**. Android export requires Godot Android export templates and the Android SDK/JDK configured in the editor.

## Development status
The raid now includes turn-based lane movement, hit-point-based siege attacks and basic enemy troop defense. Enemy defenders now use simple turn-based movement and range-based attacks; advanced pathfinding, coordinated formations and deeper combat animations remain future milestones. The code changes have not yet been run in the Godot editor or tested on a physical Android device.
