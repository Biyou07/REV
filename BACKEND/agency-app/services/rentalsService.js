// Agency app - Rentals service
// Business logic for rental management, status updates, notifications

const pool = require("../../config/db");

/**
 * Get all rental requests for cars owned by the agency
 * @param {string} agencyId - The agency UUID
 * @returns {Promise<Array>} Array of rental requests
 */
const getRentalsByAgencyId = async (agencyId) => {
  try {
    const query = `
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        r.pickup_location,
        r.return_location,
        r.created_at,
        r.updated_at,
        -- Customer details
        u.first_name as customer_first_name,
        u.last_name as customer_last_name,
        u.email as customer_email,
        u.phone as customer_phone,
        -- Car details
        c.brand,
        c.model,
        c.year,
        c.license_plate,
        c.category,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as car_image
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      INNER JOIN users u ON r.customer_id = u.id
      WHERE c.agency_id = $1
      ORDER BY r.created_at DESC
    `;

    const result = await pool.query(query, [agencyId]);
    return result.rows;
  } catch (error) {
    console.error("Error fetching rentals by agency:", error);
    throw error;
  }
};

/**
 * Get a single rental by ID (for the agency that owns the car)
 * @param {string} rentalId - The rental UUID
 * @param {string} agencyId - The agency UUID (for authorization)
 * @returns {Promise<Object>} Rental details
 */
const getRentalById = async (rentalId, agencyId) => {
  try {
    const query = `
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        r.pickup_location,
        r.return_location,
        r.created_at,
        r.updated_at,
        -- Customer details
        u.first_name as customer_first_name,
        u.last_name as customer_last_name,
        u.email as customer_email,
        u.phone as customer_phone,
        u.license_number as customer_license_number,
        -- Car details
        c.brand,
        c.model,
        c.year,
        c.license_plate,
        c.category,
        c.body_type,
        c.transmission,
        c.fuel_type,
        c.seats,
        c.doors,
        c.color,
        c.pricing,
        (
          SELECT json_agg(
            json_build_object(
              'id', ci.id,
              'image_url', ci.image_url,
              'is_main', ci.is_main
            )
          )
          FROM car_images ci
          WHERE ci.car_id = c.id
        ) as car_images
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      INNER JOIN users u ON r.customer_id = u.id
      WHERE r.id = $1 AND c.agency_id = $2
    `;

    const result = await pool.query(query, [rentalId, agencyId]);

    if (result.rows.length === 0) {
      return null;
    }

    return result.rows[0];
  } catch (error) {
    console.error("Error fetching rental by ID:", error);
    throw error;
  }
};

/**
 * Update rental status
 * @param {string} rentalId - The rental UUID
 * @param {string} status - New status (pending_approval, approved, rejected, active, completed, cancelled)
 * @param {string} agencyId - The agency UUID (for authorization)
 * @returns {Promise<Object>} Updated rental
 */
const updateRentalStatus = async (rentalId, status, agencyId) => {
  try {
    // First verify the rental belongs to this agency's car
    const verifyQuery = `
      SELECT r.id
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      WHERE r.id = $1 AND c.agency_id = $2
    `;
    const verifyResult = await pool.query(verifyQuery, [rentalId, agencyId]);

    if (verifyResult.rows.length === 0) {
      return null;
    }

    // Update the status
    const updateQuery = `
      UPDATE rentals
      SET 
        status = $1,
        updated_at = NOW()
      WHERE id = $2
      RETURNING *
    `;

    const result = await pool.query(updateQuery, [status, rentalId]);
    return result.rows[0];
  } catch (error) {
    console.error("Error updating rental status:", error);
    throw error;
  }
};

/**
 * Get rental statistics for dashboard
 * @param {string} agencyId - The agency UUID
 * @returns {Promise<Object>} Statistics object
 */
const getRentalStats = async (agencyId) => {
  try {
    const query = `
      SELECT 
        COUNT(*) as total_rentals,
        COUNT(*) FILTER (WHERE r.status = 'pending_approval') as pending_requests,
        COUNT(*) FILTER (WHERE r.status = 'active') as active_rentals,
        COUNT(*) FILTER (WHERE r.status = 'completed') as completed_rentals,
        COALESCE(SUM(r.total_price) FILTER (WHERE r.status = 'completed'), 0) as total_revenue,
        COALESCE(SUM(r.total_price) FILTER (WHERE r.status IN ('active', 'approved')), 0) as pending_revenue
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      WHERE c.agency_id = $1
    `;

    const result = await pool.query(query, [agencyId]);
    return result.rows[0];
  } catch (error) {
    console.error("Error fetching rental stats:", error);
    throw error;
  }
};

module.exports = {
  getRentalsByAgencyId,
  getRentalById,
  updateRentalStatus,
  getRentalStats,
};
