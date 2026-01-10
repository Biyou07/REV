const pool = require("../../config/db");

// Favorites Repository - Database Layer
// Handles all database queries for favorites table
class FavoritesRepository {
  // Add a car to user's favorites
  async addFavorite({ userId, carId }) {
    const query = `
      INSERT INTO favorites (user_id, car_id)
      VALUES ($1, $2)
      ON CONFLICT (user_id, car_id) DO NOTHING
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [userId, carId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Remove a car from user's favorites
  async removeFavorite({ userId, carId }) {
    const query = `
      DELETE FROM favorites
      WHERE user_id = $1 AND car_id = $2
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [userId, carId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Get all favorite cars with full details for a user
  async getFavorites(userId) {
    const query = `
      SELECT 
        f.car_id,
        f.created_at,
        c.id,
        c.brand,
        c.model,
        c.year,
        c.category,
        c.pricing,
        c.average_rating,
        c.reviews_count,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM favorites f
      JOIN cars c ON f.car_id = c.id
      WHERE f.user_id = $1
      ORDER BY f.created_at DESC
    `;

    try {
      const result = await pool.query(query, [userId]);

      // Transform data to match frontend expectations
      return result.rows.map((row) => {
        // Parse pricing (JSONB automatically parsed by PostgreSQL)
        let numOfDays = 1;
        let price = 0.0;

        if (row.pricing) {
          const pricing = row.pricing;
          numOfDays = pricing.numOfDays || 1;
          price = pricing.price || 0.0;
        }

        return {
          car_id: row.car_id,
          created_at: row.created_at,
          id: row.id,
          brand: row.brand,
          model: row.model,
          year: row.year,
          category: row.category,
          numOfDays,
          price,
          average_rating: row.average_rating || 0,
          reviews_count: row.reviews_count || 0,
          main_image: row.main_image,
        };
      });
    } catch (error) {
      throw error;
    }
  }

  // Check if a car is favorited by user
  async isFavorite({ userId, carId }) {
    const query = `
      SELECT COUNT(*) as count
      FROM favorites
      WHERE user_id = $1 AND car_id = $2
    `;

    try {
      const result = await pool.query(query, [userId, carId]);
      return parseInt(result.rows[0].count) > 0;
    } catch (error) {
      throw error;
    }
  }

  // Get favorites count for a user
  async getFavoritesCount(userId) {
    const query = `
      SELECT COUNT(*) as count
      FROM favorites
      WHERE user_id = $1
    `;

    try {
      const result = await pool.query(query, [userId]);
      return parseInt(result.rows[0].count);
    } catch (error) {
      throw error;
    }
  }

  // Clear all favorites for a user
  async clearFavorites(userId) {
    const query = `
      DELETE FROM favorites
      WHERE user_id = $1
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rowCount;
    } catch (error) {
      throw error;
    }
  }
}

module.exports = new FavoritesRepository();
