// Test app: proves Cloud Run can reach Cloud SQL, Redis and the GCS bucket.
//   GET /        -> hello
//   GET /health  -> "ok" (used by the load balancer / for quick checks)
//   GET /test    -> writes to DB + Redis + bucket, returns what it did

const express = require("express");
const { Pool } = require("pg");
const { createClient } = require("redis");
const { Storage } = require("@google-cloud/storage");

const PORT = process.env.PORT || 8080; // Cloud Run sets PORT

// --- Connections (all settings come from env vars set by Terraform) ---

const db = new Pool({
  host: process.env.DB_HOST,
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD, // injected from Secret Manager
  max: 5,
});

const redis = createClient({
  url: `redis://${process.env.REDIS_HOST}:${process.env.REDIS_PORT || 6379}`,
});
redis.on("error", (err) => console.error("Redis error:", err.message));

const bucket = new Storage().bucket(process.env.BUCKET_NAME);

// --- Routes ---

const app = express();

app.get("/", (_req, res) => {
  res.send("gcp-practice app is running. Try /test");
});

app.get("/health", (_req, res) => res.send("ok"));

app.get("/test", async (_req, res) => {
  const result = {};
  const now = new Date().toISOString();

  // 1. Cloud SQL: insert a row, return total rows
  try {
    await db.query(
      "CREATE TABLE IF NOT EXISTS visits (id SERIAL PRIMARY KEY, visited_at TIMESTAMPTZ NOT NULL)"
    );
    const row = await db.query(
      "INSERT INTO visits (visited_at) VALUES ($1) RETURNING id",
      [now]
    );
    const count = await db.query("SELECT COUNT(*) FROM visits");
    result.sql = { ok: true, inserted_id: row.rows[0].id, total_rows: Number(count.rows[0].count) };
  } catch (err) {
    result.sql = { ok: false, error: err.message };
  }

  // 2. Redis: increment a counter
  try {
    if (!redis.isOpen) await redis.connect();
    const hits = await redis.incr("visit_count");
    result.redis = { ok: true, visit_count: hits };
  } catch (err) {
    result.redis = { ok: false, error: err.message };
  }

  // 3. GCS: upload a small file
  try {
    const fileName = `visits/visit-${now}.txt`;
    await bucket.file(fileName).save(`Visited at ${now}\n`);
    result.gcs = { ok: true, uploaded: `gs://${process.env.BUCKET_NAME}/${fileName}` };
  } catch (err) {
    result.gcs = { ok: false, error: err.message };
  }

  const allOk = result.sql.ok && result.redis.ok && result.gcs.ok;
  res.status(allOk ? 200 : 500).json({ all_ok: allOk, time: now, ...result });
});

app.listen(PORT, () => console.log(`Listening on port ${PORT}`));
