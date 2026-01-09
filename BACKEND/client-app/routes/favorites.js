const express = require("express");
const router = express.Router();
const favoritesController = require("../controllers/favoritesController");
const { authenticate } = require("../middlewares/auth");

// All favorites routes require authentication

// POST /api/client/favorites - Add to favorites
router.post("/", authenticate, favoritesController.addFavorite);

// GET /api/client/favorites - Get all favorites
router.get("/", authenticate, favoritesController.getFavorites);

// DELETE /api/client/favorites/:carId - Remove from favorites
router.delete("/:carId", authenticate, favoritesController.removeFavorite);

// GET /api/client/favorites/check/:carId - Check if favorited
router.get("/check/:carId", authenticate, favoritesController.checkFavorite);

module.exports = router;
