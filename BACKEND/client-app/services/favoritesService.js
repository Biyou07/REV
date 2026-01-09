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

  // Get all favorite car IDs for a user
  async getFavorites(userId) {
    const query = `
      SELECT car_id, created_at
      FROM favorites
      WHERE user_id = $1
      ORDER BY created_at DESC
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rows;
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
