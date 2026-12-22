# SILVER CLASH

A cartoon-style village strategy game prototype for Android, built with **Godot 4**.

## Current prototype
- Village overview with Town Hall, Gold Mine, Wood Camp, Barracks, Archer Tower and Farm.
- Gold, wood, stone and food resource counters.
- Building upgrades with resource costs and real-time upgrade timers.
- A 3×3 touch-friendly village grid with movable buildings and occupied-tile protection.
- Three troop classes: Swordsman, Archer and Giant, each with different training costs and combat strength.
- Army composition is saved locally; simulated raids compare attack power against village defenses and apply troop losses and rewards.
- Appwrite account registration/sign-in UI and REST adapter.
- Cloud village save upload/download for the signed-in player.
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

## Appwrite setup (Stage 5)
1. In the Appwrite Console, create a dedicated project for SILVER CLASH (do not reuse another app's project unless you intentionally want shared identity/data).
2. Copy the project endpoint and Project ID from the project settings.
3. Create a database and a collection for player saves. Add string attributes `playerName` and `saveData` (`saveData` must be large enough for the serialized village data).
4. Enable Document Security on the collection and grant the **Users** role permission to create documents. The game writes each save document using the signed-in user ID as its document ID and user-scoped read/update permissions.
5. In the game account panel, enter the exact endpoint, Project ID, Database ID and Collection ID, then create an account or sign in.
6. Use **UPLOAD VILLAGE SAVE** and **DOWNLOAD CLOUD SAVE** to sync progress.

The Appwrite client uses a user session, not an API key. Never place an Appwrite API key in the Android client. Session credentials are stored in the app's private local data; this prototype does not yet use Android Keystore-backed encryption. Cloud saves are not authoritative for competitive multiplayer: a production game must validate resources, upgrades and battle results on trusted server functions.

## Android
This is a Godot source project, not an APK yet. Android export requires the Godot Android export templates and Android SDK/JDK configured in the editor.

## Online roadmap
The current battle is a local prototype only. Real multiplayer, player accounts, clans, matchmaking and server-authoritative combat will be added in later stages. Client-side resource values in this prototype are not secure and must not be used as production online game data.

## Planned stages
1. Playable village and resource loop.
2. Local saving, passive production and offline rewards (implemented). 
3. Building placement and timed upgrades (prototype implementation added; runtime testing pending).
4. Troop classes, saved army composition and local raid simulation (prototype implementation added; runtime testing pending).
5. Player accounts and Appwrite cloud save (client integration added; requires project setup and runtime testing).
6. Matchmaking, server validation and multiplayer.
7. Clans, leagues, progression and polish.
