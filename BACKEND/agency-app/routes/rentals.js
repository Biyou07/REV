// Agency app - Rental management routes
// Routes: GET /rentals, GET /rentals/:id, PATCH /rentals/:id/status

const express = require("express");
const router = express.Router();
const rentalsController = require("../controllers/rentalsController");
const { authenticate } = require("../middlewares/auth");

// All rental routes require authentication
router.use(authenticate);

// GET /api/agency/rentals/stats
// Must come before /:id route to avoid matching "stats" as an ID
router.get("/stats", rentalsController.getStats);

// GET /api/agency/rentals
router.get("/", rentalsController.getRentals);

// GET /api/agency/rentals/:id
router.get("/:id", rentalsController.getRentalById);

// PATCH /api/agency/rentals/:id/status
router.patch("/:id/status", rentalsController.updateRentalStatus);

module.exports = router;
