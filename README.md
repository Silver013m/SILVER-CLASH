# SILVER CLASH

A cartoon-style, **offline-first** village strategy prototype for Android, built with Godot 4.

## Current prototype
- Village overview with Town Hall, Gold Mine, Wood Camp, Barracks, Archer Tower and Farm.
- Gold, wood, stone and food resource counters.
- Build offline village Walls (80 wood + 30 stone) and Traps (100 wood + 60 gold), then tap an empty village tile to place them. Placed wall/trap coordinates and remaining ready inventory are saved locally; occupied building/defense tiles cannot be reused. Wall and trap upgrades persist through level 5: stronger walls reduce breach damage and stronger traps deal more one-use damage. **TEST VILLAGE DEFENSE** launches a 5×5, three-wave offline simulation with increasing enemy counts and HP. Raiders use obstacle-aware shortest-step movement, avoid occupied cells, trigger traps, and attack the HQ or nearby Archer Tower. The tower automatically targets the nearest raider.
- Building upgrades with resource costs and real-time upgrade timers.
- A 3×3 touch-friendly village grid with movable buildings and occupied-tile protection.
- Three troop classes: Swordsman, Archer and Giant, with different training costs and combat strength.
- Upgrade Swordsmen, Archers and Giants independently up to level 5. Each level costs gold, wood and food, increases troop HP by 15% and attack damage by 20%, and is saved locally.
- Recruit a unique Guardian hero with village resources, upgrade the hero up to level 5, and deploy the hero once per raid. The Guardian has level-scaled HP and damage; the one-use Rally skill restores 35% HP to all deployed troops.
- Prepare and store offline Healing and Fireball spells using village resources. Each spell can be used once per raid: Healing restores up to 40% HP to all deployed troops; Fireball deals 45 damage to each enemy defender and 35 damage to the defense tower. Spell inventory persists locally.
- Ten-stage offline campaign with locally saved progress. Clear a stage to unlock the next; enemy defender count, HP, tower strength, HQ HP and incoming damage scale upward. Higher stages grant larger resource rewards, and unlocked stages can be replayed.
- Local save data for resources, army, building levels, positions and upgrade timers, plus defense upgrade levels, HQ/tower damage and the latest ten defense results.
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

## Village defense progression
- Defend against three consecutive waves. Each new wave increases raider count and hit points; clearing all waves grants gold, wood and food based on the result.
- Walls obstruct raider routes; traps are consumed when triggered. The Archer Tower fires once per turn at the nearest raider. Raiders that reach the HQ damage it; raiders adjacent to the Archer Tower damage that building.
- Wall and Trap upgrades can each reach level 5. Wall upgrades reduce incoming HQ breach damage; Trap upgrades increase trap damage.
- HQ and Archer Tower damage persists locally between sessions. Use **Repair Village** to restore both buildings for a resource cost. The last ten victories/defeats are available through **DEFENSE HISTORY**.
- The defense board reports wave, turn, remaining raiders, HQ health and breaches. A successful three-wave defense pays a resource reward; defeat is recorded without granting victory rewards.

## Automated source validation
- GitHub Actions workflow `.github/workflows/godot-validation.yml` installs Godot 4.4.1 and runs a headless editor import followed by a short headless launch whenever this development branch is updated. Check the repository Actions tab for the result; a workflow file being committed does not itself mean the run passed.

## Android export preparation
1. Open the project in Godot 4 and confirm the project runs in the editor.
2. Install the matching Godot Android export templates.
3. Configure Android SDK and JDK paths in Editor Settings, then install the Android build template when prompted.
4. Add an Android export preset, set the package identifier and app icon, and configure signing for release builds.
5. Export a debug APK and install it on a physical Android device. Test portrait/landscape layout, touch controls, save/load, offline production and multi-wave defense.
6. Create a signed release APK only after the debug build passes device testing.

## Offline design
Core gameplay does not require an account, internet connection, matchmaking or a remote server. Save data is stored locally in Godot's user:// storage. Cloud sync and online multiplayer are not part of the current plan.

## Open the project
1. Install Godot 4.
2. Download this repository as a ZIP and extract it.
3. In Godot, choose Import and select project.godot.
4. Open the project and press F6 or F5 to run.

## Android
This repository contains Godot source code and an automated Android debug export workflow. A downloadable APK exists only after the **Android debug APK** workflow completes successfully and publishes its artifact.

## Development status
The raid now includes turn-based lane movement, hit-point-based siege attacks and basic enemy troop defense. Village defense now has three waves, obstacle-aware movement, persistent HQ/tower damage, repair costs, upgradeable walls/traps, victory rewards and a ten-entry history. The source has been updated for Android export preparation and a GitHub Actions headless validation workflow has been added. The headless validation workflow has passed. The Android debug APK workflow is being added; no APK export or physical-device test has yet been confirmed.
