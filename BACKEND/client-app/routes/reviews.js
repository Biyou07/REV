// Client app - Review routes
// Routes: POST /reviews, GET /reviews/car/:carId, PUT /reviews/:id, DELETE /reviews/:id

const express = require("express");
const router = express.Router();
const reviewsController = require("../controllers/reviewsController");
const { authenticate } = require("../middlewares/auth");

// Create a new review (protected)
router.post("/", authenticate, reviewsController.createReview);

// Get reviews for a car (public)
router.get("/car/:carId", reviewsController.getCarReviews);

// Check if user has reviewed a rental (protected)
router.get("/check/:rentalId", authenticate, reviewsController.checkReview);

// Get user's review for a rental (protected)
router.get("/rental/:rentalId", authenticate, reviewsController.getUserReview);

// Update an existing review (protected)
router.put("/:reviewId", authenticate, reviewsController.updateReview);

module.exports = router;
