# SILVER CLASH

A cartoon-style village strategy game prototype for Android, built with **Godot 4**.

## Current prototype
- Village overview with Town Hall, Gold Mine, Wood Camp, Barracks, Archer Tower and Farm.
- Gold, wood, stone and food resource counters.
- Building upgrades with resource costs and real-time upgrade timers.
- A 3×3 touch-friendly village grid with movable buildings and occupied-tile protection.
- Three troop classes: Swordsman, Archer and Giant, each with different training costs and combat strength.
- Army composition is saved locally; simulated raids compare attack power against village defenses and apply troop losses and rewards.
- A placeholder training battle that rewards resources.
- Automatic local saving of resources, troops and building levels.
- Passive gold, wood and food production while the game is open.
- Capped offline production when the player returns (up to 8 hours).
- Building positions and upgrade completion timestamps are saved locally.

## Open the project
1. Install Godot 4.
2. Download this repository as a ZIP and extract it.
3. In Godot, choose **Import** and select the extracted `project.godot`.
4. Open the project and press **F6** or **F5** to run.

## Android
This is a Godot source project, not an APK yet. Android export requires the Godot Android export templates and Android SDK/JDK configured in the editor.

## Online roadmap
The current battle is a local prototype only. Real multiplayer, player accounts, clans, matchmaking and server-authoritative combat will be added in later stages. Client-side resource values in this prototype are not secure and must not be used as production online game data.

## Planned stages
1. Playable village and resource loop.
2. Local saving, passive production and offline rewards (implemented). 
3. Building placement and timed upgrades (prototype implementation added; runtime testing pending).
4. Troop classes, saved army composition and local raid simulation (prototype implementation added; runtime testing pending).
5. Player accounts and cloud save.
6. Matchmaking, server validation and multiplayer.
7. Clans, leagues, progression and polish.
