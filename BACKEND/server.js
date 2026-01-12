const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const morgan = require("morgan");
require("dotenv").config();

const config = require("./config");

// Client app routes
const usersRoutes = require("./client-app/routes/users");
const favoritesRoutes = require("./client-app/routes/favorites");
const rentalsRoutes = require("./client-app/routes/rentals");
const carsRoutes = require("./client-app/routes/cars");
const reviewsRoutes = require("./client-app/routes/reviews");
const errorHandler = require("./client-app/middlewares/errorHandler");

// Agency app routes
const agencyCarsRoutes = require("./agency-app/routes/cars");
const agencyRentalsRoutes = require("./agency-app/routes/rentals");
const agencyProfileRoutes = require("./agency-app/routes/profile");
const agencyErrorHandler = require("./agency-app/middlewares/errorHandler");

// Create Express application
const app = express();

// ==========================================
// MIDDLEWARE
// ==========================================

// Security headers
app.use(helmet());

// CORS - Allow cross-origin requests
app.use(cors(config.cors));

// Body parsing
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Logging
if (config.nodeEnv === "development") {
  app.use(morgan("dev"));
}

// ==========================================
// ROUTES
// ==========================================

// Health check endpoint
app.get("/health", (req, res) => {
  res.json({
    success: true,
    message: "Server is running",
    timestamp: new Date().toISOString(),
  });
});

// Client app routes
app.use(`${config.api.clientPrefix}/users`, usersRoutes);
app.use(`${config.api.clientPrefix}/favorites`, favoritesRoutes);
app.use(`${config.api.clientPrefix}/rentals`, rentalsRoutes);
app.use(`${config.api.clientPrefix}/cars`, carsRoutes);
app.use(`${config.api.clientPrefix}/reviews`, reviewsRoutes);

// Agency app routes
app.use(`${config.api.agencyPrefix}/cars`, agencyCarsRoutes);
app.use(`${config.api.agencyPrefix}/rentals`, agencyRentalsRoutes);
app.use(`${config.api.agencyPrefix}/profile`, agencyProfileRoutes);

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "Route not found",
  });
});

// Error handling middleware (must be last)
app.use(errorHandler);

// ==========================================
// START SERVER
// ==========================================

const PORT = config.port;
const HOST = "0.0.0.0"; // Listen on all network interfaces (allows external devices to connect)

app.listen(PORT, HOST, () => {
  console.log(`
    ========================================
    🚀 Car Rental API Server Started
    ========================================
    Environment: ${config.nodeEnv}
    Port: ${PORT}
    Host: ${HOST} (accessible from network)
    Local: http://localhost:${PORT}${config.api.clientPrefix}
    Network: http://172.20.10.2:${PORT}${config.api.clientPrefix}
    
    Endpoints:
    - POST ${config.api.clientPrefix}/users/register
    - POST ${config.api.clientPrefix}/users/login
    - GET  ${config.api.clientPrefix}/users/email-exists
    - GET  ${config.api.clientPrefix}/users/:id
    ========================================
  `);
});

module.exports = app;
