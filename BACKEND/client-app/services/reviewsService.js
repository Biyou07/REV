const pool = require("../../config/db");
const loggerService = require("../../services/loggerService");

/**
 * Create a new review for a rental
 */
const createReview = async (userId, rentalId, carId, rating, comment) => {
  try {
    console.log(`📝 Creating review for rental ${rentalId} by user ${userId}`);

    // Check if review already exists for this rental
    const existingReview = await pool.query(
      "SELECT id FROM reviews WHERE rental_id = $1 AND user_id = $2",
      [rentalId, userId]
    );

    if (existingReview.rows.length > 0) {
      throw new Error("Review already exists for this rental");
    }

    // Insert review
    const result = await pool.query(
      `INSERT INTO reviews (rental_id, car_id, user_id, rating, comment)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, rental_id, car_id, user_id, rating, comment, created_at`,
      [rentalId, carId, userId, rating, comment || null]
    );

    console.log(`✅ Review created successfully: ${result.rows[0].id}`);

    // Log the review activity for the agency
    try {
      await loggerService.log({
        userId: userId,
        action: "CAR_REVIEWED",
        entityType: "car",
        entityId: carId,
        details: `Rating: ${rating}/5${comment ? ' - ' + (comment.length > 50 ? comment.substring(0, 50) + '...' : comment) : ''}`,
      });
    } catch (logError) {
      console.error("Failed to log review activity:", logError);
    }

    return result.rows[0];
  } catch (error) {
    console.error("❌ Error in createReview service:", error);
    throw error;
  }
};

/**
 * Get reviews for a specific car
 */
const getCarReviews = async (carId) => {
  try {
    const result = await pool.query(
      `SELECT r.*, u.first_name, u.last_name
       FROM reviews r
       JOIN users u ON r.user_id = u.id
       WHERE r.car_id = $1
       ORDER BY r.created_at DESC`,
      [carId]
    );

    return result.rows;
  } catch (error) {
    console.error("Error in getCarReviews service:", error);
    throw error;
  }
};

/**
 * Check if user has already reviewed a rental
 */
const hasUserReviewed = async (userId, rentalId) => {
  try {
    const result = await pool.query(
      "SELECT id FROM reviews WHERE rental_id = $1 AND user_id = $2",
      [rentalId, userId]
    );

    return result.rows.length > 0;
  } catch (error) {
    console.error("Error in hasUserReviewed service:", error);
    throw error;
  }
};

/**
 * Get user's review for a specific rental
 */
const getUserReviewForRental = async (userId, rentalId) => {
  try {
    const result = await pool.query(
      "SELECT id, rental_id, car_id, user_id, rating, comment, created_at, updated_at FROM reviews WHERE rental_id = $1 AND user_id = $2",
      [rentalId, userId]
    );

    return result.rows.length > 0 ? result.rows[0] : null;
  } catch (error) {
    console.error("Error in getUserReviewForRental service:", error);
    throw error;
  }
};

/**
 * Update an existing review
 */
const updateReview = async (reviewId, userId, rating, comment) => {
  try {
    console.log(`📝 Updating review ${reviewId} by user ${userId}`);

    const result = await pool.query(
      `UPDATE reviews 
       SET rating = $1, comment = $2, updated_at = NOW()
       WHERE id = $3 AND user_id = $4
       RETURNING id, rental_id, car_id, user_id, rating, comment, created_at, updated_at`,
      [rating, comment || null, reviewId, userId]
    );

    if (result.rows.length === 0) {
      throw new Error("Review not found or unauthorized");
    }

    console.log(`✅ Review updated successfully: ${result.rows[0].id}`);
    return result.rows[0];
  } catch (error) {
    console.error("❌ Error in updateReview service:", error);
    throw error;
  }
};

module.exports = {
  createReview,
  getCarReviews,
  hasUserReviewed,
  getUserReviewForRental,
  updateReview,
};
