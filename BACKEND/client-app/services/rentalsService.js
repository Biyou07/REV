const pool = require("../../config/db");

// Rentals Repository - Database Layer
// Handles all database queries for rentals table
class RentalsRepository {
  // Create a new rental
  async createRental({
    customerId,
    carId,
    startDate,
    endDate,
    totalPrice,
    status = "active",
    pickupLocation,
    dropoffLocation,
  }) {
    const query = `
      INSERT INTO rentals (
        customer_id, car_id, start_date, end_date, 
        total_price, status, pickup_location, dropoff_location
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
      RETURNING *
    `;

    const values = [
      customerId,
      carId,
      startDate,
      endDate,
      totalPrice,
      status,
      pickupLocation || null,
      dropoffLocation || null,
    ];

    try {
      const result = await pool.query(query, values);
      return result.rows[0];
    } catch (error) {
      throw error;
    }
  }

  // Get all rentals for a user
  async getRentalsByUserId(userId) {
    const query = `
      SELECT *
      FROM rentals
      WHERE customer_id = $1
      ORDER BY created_at DESC
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rows;
    } catch (error) {
      throw error;
    }
  }

  // Get rental by ID
  async getRentalById(rentalId) {
    const query = `
      SELECT *
      FROM rentals
      WHERE id = $1
    `;

    try {
      const result = await pool.query(query, [rentalId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Update rental status
  async updateRentalStatus(rentalId, status) {
    const query = `
      UPDATE rentals
      SET status = $1, updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [status, rentalId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Get active rentals for a user
  async getActiveRentals(userId) {
    const query = `
      SELECT *
      FROM rentals
      WHERE customer_id = $1 AND status = 'active'
      ORDER BY start_date DESC
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rows;
    } catch (error) {
      throw error;
    }
  }

  // Get rentals count for a user
  async getRentalsCount(userId) {
    const query = `
      SELECT COUNT(*) as count
      FROM rentals
      WHERE customer_id = $1
    `;

    try {
      const result = await pool.query(query, [userId]);
      return parseInt(result.rows[0].count);
    } catch (error) {
      throw error;
    }
  }

  // Delete a rental (cancel before start)
  async deleteRental(rentalId) {
    const query = `
      DELETE FROM rentals
      WHERE id = $1
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [rentalId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }
}

module.exports = new RentalsRepository();
