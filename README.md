# SILVER CLASH

A cartoon-style, **offline-first** village strategy prototype for Android, built with Godot 4.

## Current prototype
- Village overview with Town Hall, Gold Mine, Wood Camp, Barracks, Archer Tower and Farm.
- Gold, wood, stone and food resource counters.
- Building upgrades with resource costs and real-time upgrade timers.
- A 3×3 touch-friendly village grid with movable buildings and occupied-tile protection.
- Three troop classes: Swordsman, Archer and Giant, with different training costs and combat strength.
- Local save data for resources, army, building levels, positions and upgrade timers.
- Passive resource production and capped offline production (up to 8 hours).
- A 5×5 tactical offline raid board with enemy HQ and defense tower markers.
- Select Swordsmen, Archers or Giants and deploy them on the bottom two rows before attacking.
- Retreat returns all deployed troops; resolving a raid calculates victory, 1–3 stars, loot and troop losses.
- AI defense strength scales with Town Hall and Archer Tower levels, with randomized variation.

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
The raid now has a tactical deployment board, but combat resolution is still calculated from deployed troop strength. Individual unit movement, attack animations, pathfinding and destructible defenses remain future milestones. The code changes have not yet been run in the Godot editor or tested on a physical Android device.
