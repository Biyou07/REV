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
    status = "reserved",
    pickupLocation,
    returnLocation,
  }) {
    const query = `
      INSERT INTO rentals (
        customer_id, car_id, start_date, end_date, 
        total_price, status, pickup_location, return_location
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
      pickupLocation,
      returnLocation,
    ];

    try {
      const result = await pool.query(query, values);
      return result.rows[0];
    } catch (error) {
      throw error;
    }
  }

  // Get all rentals for a user with full car details
  async getRentalsByUserId(userId) {
    const query = `
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        r.created_at,
        r.pickup_location,
        r.return_location,
        c.brand,
        c.model,
        c.year,
        c.average_rating,
        a.name as agency_name,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM rentals r
      JOIN cars c ON r.car_id = c.id
      JOIN agencies a ON c.agency_id = a.id
      WHERE r.customer_id = $1
      ORDER BY r.created_at DESC
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rows;
    } catch (error) {
      throw error;
    }
  }

  // Get rental by ID with full car details
  async getRentalById(rentalId) {
    const query = `
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        r.created_at,
        r.pickup_location,
        r.return_location,
        c.brand,
        c.model,
        c.year,
        c.average_rating,
        a.name as agency_name,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM rentals r
      JOIN cars c ON r.car_id = c.id
      JOIN agencies a ON c.agency_id = a.id
      WHERE r.id = $1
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
