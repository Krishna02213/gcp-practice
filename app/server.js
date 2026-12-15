// Test app: proves Cloud Run can reach Cloud SQL, Redis and the GCS bucket.
//   GET /        -> hello
//   GET /health  -> "ok" (used by the load balancer / for quick checks)
//   GET /test    -> writes to DB + Redis + bucket, returns what it did

const express = require("express"); // Web server framework
const { Pool } = require("pg"); // PostgreSQL client (Pool = reusable connections)
const { createClient } = require("redis"); // Redis client
const { Storage } = require("@google-cloud/storage"); // Google Cloud Storage client

const PORT = process.env.PORT || 8080; // Cloud Run sets PORT

// --- Connections (all settings come from env vars set by Terraform) ---

// Pool of database connections
const db = new Pool({
  host: process.env.DB_HOST, // Private IP of Cloud SQL
  database: process.env.DB_NAME, // Database name
  user: process.env.DB_USER, // Database user
  password: process.env.DB_PASSWORD, // injected from Secret Manager
  max: 5, // At most 5 open connections per app instance
});

// Redis client (it connects later, on the first /test call)
const redis = createClient({
  // Redis address; the port defaults to 6379
  url: `redis://${process.env.REDIS_HOST}:${process.env.REDIS_PORT || 6379}`,
});
// Log Redis errors so they don't crash the app
redis.on("error", (err) => console.error("Redis error:", err.message));

// Bucket to upload to (login uses Cloud Run's service account)
const bucket = new Storage().bucket(process.env.BUCKET_NAME);

// --- Routes ---

const app = express(); // Create the web app

// Home page: shows that the app is running
app.get("/", (_req, res) => {
  res.send("gcp-practice app is running. Try /test"); // Send a plain text reply
});

// Health check: always replies "ok"
app.get("/health", (_req, res) => res.send("ok"));

// Test page: tries all three services
app.get("/test", async (_req, res) => {
  const result = {}; // Collects the result of each test
  const now = new Date().toISOString(); // Current time as text, e.g. 2025-01-31T10:00:00.000Z

  // 1. Cloud SQL: insert a row, return total rows
  try {
    // Create the table the first time only
    await db.query(
      "CREATE TABLE IF NOT EXISTS visits (id SERIAL PRIMARY KEY, visited_at TIMESTAMPTZ NOT NULL)"
    );
    // Add one row; RETURNING id gives back the new row's ID
    const row = await db.query(
      // $1 is a safe placeholder (prevents SQL injection)
      "INSERT INTO visits (visited_at) VALUES ($1) RETURNING id",
      [now] // Value that replaces $1
    );
    const count = await db.query("SELECT COUNT(*) FROM visits"); // Count all rows in the table
    // Save the success details
    result.sql = { ok: true, inserted_id: row.rows[0].id, total_rows: Number(count.rows[0].count) };
  } catch (err) {
    // If anything above failed, save the error instead of crashing
    result.sql = { ok: false, error: err.message }; // Mark the SQL test as failed
  }

  // 2. Redis: increment a counter
  try {
    if (!redis.isOpen) await redis.connect(); // Connect only if not already connected
    const hits = await redis.incr("visit_count"); // Add 1 to the counter and get the new value
    result.redis = { ok: true, visit_count: hits }; // Save the success details
  } catch (err) {
    // If Redis failed, save the error and continue
    result.redis = { ok: false, error: err.message }; // Mark the Redis test as failed
  }

  // 3. GCS: upload a small file
  try {
    const fileName = `visits/visit-${now}.txt`; // Unique file name based on the time
    // Create the file in the bucket with one line of text
    await bucket.file(fileName).save(`Visited at ${now}\n`);
    // Save the success details
    result.gcs = { ok: true, uploaded: `gs://${process.env.BUCKET_NAME}/${fileName}` };
  } catch (err) {
    // If the upload failed, save the error and continue
    result.gcs = { ok: false, error: err.message }; // Mark the GCS test as failed
  }

  // True only if all three tests passed
  const allOk = result.sql.ok && result.redis.ok && result.gcs.ok;
  // Reply with JSON: status 200 if all passed, otherwise 500
  res.status(allOk ? 200 : 500).json({ all_ok: allOk, time: now, ...result });
});

// Start the server and wait for requests
app.listen(PORT, () => console.log(`Listening on port ${PORT}`));
