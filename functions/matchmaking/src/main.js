import { Client, Databases, Query } from "node-appwrite";

/**
 * SILVER CLASH Stage 6: opponent discovery only.
 * Required variables: DATABASE_ID, PLAYER_SAVES_COLLECTION_ID, APPWRITE_API_KEY.
 * Appwrite supplies APPWRITE_FUNCTION_API_ENDPOINT and APPWRITE_FUNCTION_PROJECT_ID.
 */
export default async ({ req, res, log, error }) => {
  try {
    const userId = req.headers["x-appwrite-user-id"];
    if (!userId) return res.json({ matched: false, message: "Sign in to search for opponents." }, 401);

    const databaseId = process.env.DATABASE_ID;
    const collectionId = process.env.PLAYER_SAVES_COLLECTION_ID;
    const apiKey = process.env.APPWRITE_API_KEY;
    if (!databaseId || !collectionId || !apiKey) {
      error("Matchmaking function is missing required environment variables.");
      return res.json({ matched: false, message: "Matchmaking service is not configured." }, 500);
    }

    const client = new Client()
      .setEndpoint(process.env.APPWRITE_FUNCTION_API_ENDPOINT)
      .setProject(process.env.APPWRITE_FUNCTION_PROJECT_ID)
      .setKey(apiKey);
    const databases = new Databases(client);
    const own = await databases.getDocument(databaseId, collectionId, userId);
    let ownSave = {};
    try { ownSave = JSON.parse(own.saveData || "{}"); } catch { ownSave = {}; }
    const ownLevel = Math.max(1, Number(ownSave.town_hall_level || 1));
    const requested = await req.json().catch(() => ({}));
    const targetLevel = Math.max(1, Number(requested.townHallLevel || ownLevel));

    const candidates = await databases.listDocuments(databaseId, collectionId, [Query.limit(100)]);
    const opponents = candidates.documents
      .filter((doc) => doc.$id !== userId)
      .map((doc) => {
        let save = {};
        try { save = JSON.parse(doc.saveData || "{}"); } catch { save = {}; }
        const level = Math.max(1, Number(save.town_hall_level || 1));
        return {
          playerName: String(doc.playerName || "Chief").slice(0, 24),
          townHallLevel: level,
          power: Math.max(0, Number(save.troops || 0)),
          distance: Math.abs(level - targetLevel)
        };
      })
      .filter((player) => player.distance <= 2)
      .sort((a, b) => a.distance - b.distance);

    if (opponents.length === 0) return res.json({ matched: false, message: "No suitable opponent found." });
    const nearestDistance = opponents[0].distance;
    const pool = opponents.filter((player) => player.distance === nearestDistance);
    return res.json({ matched: true, opponent: pool[Math.floor(Math.random() * pool.length)] });
  } catch (e) {
    error(e?.stack || String(e));
    return res.json({ matched: false, message: "Could not search for opponents." }, 500);
  }
};
