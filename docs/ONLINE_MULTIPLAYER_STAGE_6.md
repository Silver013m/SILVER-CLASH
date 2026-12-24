# SILVER CLASH — Stage 6: Online opponent discovery

## What this stage adds
- A Godot MatchmakingService that invokes an Appwrite Function using the signed-in player's Appwrite session cookie.
- A server-side function that derives the caller identity from Appwrite's trusted execution header, reads player save documents, and selects a nearby Town Hall level.
- The function returns only a small opponent scouting summary. It does not award loot, change resources, or decide battle outcomes.

## Appwrite setup
1. Deploy the functions/matchmaking folder as an Appwrite Function using a Node.js runtime compatible with node-appwrite.
2. Set function variables DATABASE_ID, PLAYER_SAVES_COLLECTION_ID, and APPWRITE_API_KEY. Appwrite provides APPWRITE_FUNCTION_API_ENDPOINT and APPWRITE_FUNCTION_PROJECT_ID to function runtimes.
3. Give the function API key only the database read scope required for the player-save collection. Never put this key in the Android app or repository.
4. Configure function execute permission for authenticated users. The function independently rejects executions without Appwrite's injected x-appwrite-user-id.
5. Configure the deployed Function ID in the game and call MatchmakingService.configure() with the Appwrite endpoint, project ID, Function ID, and current session secret from the existing Appwrite service.

## Important current limitations
- This is opponent discovery, not a completed multiplayer battle system.
- Existing player save documents are client-writable. Town Hall level and troop counts are therefore not trusted competitive data.
- Do not grant rewards or accept battle outcomes based on this response. Production PvP needs server-authoritative player state, battle simulation, replay/anti-cheat validation, rate limits, and atomic reward updates.
- The function currently scans at most 100 save documents. A production queue should use indexed matchmaking fields and pagination/queue expiry.
- No APK build or Godot runtime test has been performed by this source change.

## Next implementation
Create server-authoritative battle start/finish endpoints, move competitive state to server-owned documents, and add a matchmaking screen to the main scene after the Function ID is configured.
