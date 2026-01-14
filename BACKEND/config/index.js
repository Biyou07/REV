require("dotenv").config();

// Application Configuration
// Centralized config values loaded from environment variables
module.exports = {
  // Server configuration
  port: process.env.PORT || 3000,
  host: process.env.HOST || "0.0.0.0", // Listen on all interfaces for network access
  nodeEnv: process.env.NODE_ENV || "development",

  // Database configuration
  database: {
    host: process.env.DB_HOST || "localhost",
    port: process.env.DB_PORT || 5432,
    name: process.env.DB_NAME || "car_rental",
    user: process.env.DB_USER || "postgres",
    password: process.env.DB_PASSWORD,
  },

  // JWT configuration
  jwt: {
    secret: process.env.JWT_SECRET || "your-secret-key-change-in-production",
    expiresIn: process.env.JWT_EXPIRES_IN || "7d",
  },

  // API configuration
  api: {
    clientPrefix: process.env.CLIENT_API_PREFIX || "/api/client",
    agencyPrefix: process.env.AGENCY_API_PREFIX || "/api/agency",
  },

  // CORS configuration
  cors: {
    origin: process.env.CORS_ORIGIN || "*",
  },
};
