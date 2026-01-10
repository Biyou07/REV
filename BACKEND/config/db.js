const { Pool } = require("pg");
require("dotenv").config();

// PostgreSQL/Supabase connection pool
// Handles database connections efficiently
const pool = new Pool({
  host: process.env.DB_HOST || "localhost",
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || "car_rental",
  user: process.env.DB_USER || "postgres",
  password: process.env.DB_PASSWORD,

  // SSL configuration for Supabase pooler
  ssl: {
    rejectUnauthorized: false, // Required for Supabase pooler connections
  },

  // Connection pool settings
  max: 20, // Maximum number of clients in pool
  idleTimeoutMillis: 30000, // Close idle clients after 30 seconds
  connectionTimeoutMillis: 10000, // Increased timeout for Supabase (10 seconds)
});

// Test database connection
pool.on("connect", () => {
  console.log("Connected to PostgreSQL database");
});

pool.on("error", (err) => {
  console.error("Unexpected database error:", err);
  process.exit(-1);
});

module.exports = pool;
