// Client app - Reviews controller
// Handles review submission, editing, deletion

const reviewsService = require("../services/reviewsService");

/**
 * POST /api/client/reviews
 * Create a new review
 */
const createReview = async (req, res) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ error: "User not authenticated" });
    }

    const { rentalId, carId, rating, comment } = req.body;

    // Validate required fields
    if (!rentalId || !carId || !rating) {
      return res.status(400).json({
        error: "Missing required fields: rentalId, carId, rating",
      });
    }

    // Validate rating range
    if (rating < 1 || rating > 5) {
      return res.status(400).json({
        error: "Rating must be between 1 and 5",
      });
    }

    const review = await reviewsService.createReview(
      userId,
      rentalId,
      carId,
      rating,
      comment
    );

    res.status(201).json(review);
  } catch (error) {
    console.error("Error creating review:", error);

    if (error.message === "Review already exists for this rental") {
      return res.status(409).json({ error: error.message });
    }

    res.status(500).json({ error: "Failed to create review" });
  }
};

/**
 * GET /api/client/reviews/car/:carId
 * Get all reviews for a car
 */
const getCarReviews = async (req, res) => {
  try {
    const { carId } = req.params;

    const reviews = await reviewsService.getCarReviews(carId);

    res.json(reviews);
  } catch (error) {
    console.error("Error fetching car reviews:", error);
    res.status(500).json({ error: "Failed to fetch reviews" });
  }
};

/**
 * GET /api/client/reviews/check/:rentalId
 * Check if user has reviewed a rental
 */
const checkReview = async (req, res) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ error: "User not authenticated" });
    }

    const { rentalId } = req.params;

    const hasReviewed = await reviewsService.hasUserReviewed(userId, rentalId);

    res.json({ hasReviewed });
  } catch (error) {
    console.error("Error checking review:", error);
    res.status(500).json({ error: "Failed to check review" });
  }
};

/**
 * GET /api/client/reviews/rental/:rentalId
 * Get user's review for a specific rental
 */
const getUserReview = async (req, res) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ error: "User not authenticated" });
    }

    const { rentalId } = req.params;

    const review = await reviewsService.getUserReviewForRental(
      userId,
      rentalId
    );

    res.json(review);
  } catch (error) {
    console.error("Error fetching user review:", error);
    res.status(500).json({ error: "Failed to fetch review" });
  }
};

/**
 * PUT /api/client/reviews/:reviewId
 * Update an existing review
 */
const updateReview = async (req, res) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ error: "User not authenticated" });
    }

    const { reviewId } = req.params;
    const { rating, comment } = req.body;

    // Validate rating
    if (!rating || rating < 1 || rating > 5) {
      return res.status(400).json({
        error: "Rating must be between 1 and 5",
      });
    }

    const review = await reviewsService.updateReview(
      reviewId,
      userId,
      rating,
      comment
    );

    res.json(review);
  } catch (error) {
    console.error("Error updating review:", error);

    if (error.message === "Review not found or unauthorized") {
      return res.status(404).json({ error: error.message });
    }

    res.status(500).json({ error: "Failed to update review" });
  }
};

module.exports = {
  createReview,
  getCarReviews,
  checkReview,
  getUserReview,
  updateReview,
};
