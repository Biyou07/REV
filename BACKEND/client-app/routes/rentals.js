const express = require("express");
const router = express.Router();
const rentalsController = require("../controllers/rentalsController");
const { authenticate } = require("../middlewares/auth");

// All rentals routes require authentication

// POST /api/client/rentals - Create new rental
router.post("/", authenticate, rentalsController.createRental);

// GET /api/client/rentals - Get all rentals for user
router.get("/", authenticate, rentalsController.getRentals);

// GET /api/client/rentals/active - Get active rentals
router.get("/active", authenticate, rentalsController.getActiveRentals);

// GET /api/client/rentals/:id - Get rental by ID
router.get("/:id", authenticate, rentalsController.getRentalById);

// PUT /api/client/rentals/:id/status - Update rental status
router.put("/:id/status", authenticate, rentalsController.updateRentalStatus);

// DELETE /api/client/rentals/:id - Delete rental
router.delete("/:id", authenticate, rentalsController.deleteRental);

module.exports = router;
