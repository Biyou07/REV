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
        r.total_price::double precision as total_price,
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
        r.total_price::double precision as total_price,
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

const logger = require("../../services/loggerService");

/**
 * Update rental status
 * @param {string} rentalId - The rental UUID
 * @param {string} status - New status (pending_approval, approved, rejected, active, completed, cancelled)
 * @param {string} agencyId - The agency UUID (for authorization)
 * @returns {Promise<Object>} Updated rental
 */
const updateRentalStatus = async (rentalId, status, agencyId) => {
  const fcmService = require("../../shared/services/fcmService");
  const rentalsRepo = require("../../client-app/services/rentalsService");
  try {
    // First verify the rental belongs to this agency's car
    const verifyQuery = `
      SELECT r.id, r.customer_id, r.car_id, c.brand, c.model
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      WHERE r.id = $1 AND c.agency_id = $2
    `;
    const verifyResult = await pool.query(verifyQuery, [rentalId, agencyId]);

    if (verifyResult.rows.length === 0) {
      return null;
    }

    const { customer_id: customerId, car_id: carId, brand, model } = verifyResult.rows[0];

    // Update the status
    const updateQuery = `
      UPDATE rentals
      SET 
        status = $1,
        updated_at = NOW()
      WHERE id = $2
      RETURNING id, customer_id, car_id, start_date, end_date, total_price::double precision as total_price, status, pickup_location, return_location, created_at, updated_at
    `;

    const result = await pool.query(updateQuery, [status, rentalId]);
    const updatedRental = result.rows[0];

    // Log the action
    let action = "RENTAL_UPDATED";
    if (status === "reserved") action = "RENTAL_APPROVED";
    if (status === "rejected") action = "RENTAL_REJECTED";
    if (status === "rented") action = "RENTAL_ACTIVATED";
    if (status === "completed") action = "RENTAL_COMPLETED";
    if (status === "cancelled") action = "RENTAL_CANCELLED";
    if (status === "overdue") action = "RENTAL_OVERDUE";

    await logger.log({
      userId: customerId,
      action: action,
      entityType: "rental",
      entityId: rentalId,
      details: `Rental status for ${brand} ${model} changed to ${status}`
    });

    // Send FCM notification for status changes
    console.log(`🔔 Checking if notification needed for status: ${status}`);
    try {
      if (status === "reserved") {
        // Rental approved
        console.log(`📤 Sending approval notification to user ${customerId}`);
        const result = await fcmService.sendAndSaveNotification(customerId, {
          title: "Rental Approved! 🎉",
          body: `Your rental request for ${brand} ${model} has been approved.`,
          type: "rental_approved",
          relatedEntityId: rentalId,
        });
        console.log(`✅ Notification result: ${result}`);
      } else if (status === "rejected") {
        // Rental rejected
        console.log(`📤 Sending rejection notification to user ${customerId}`);
        const result = await fcmService.sendAndSaveNotification(customerId, {
          title: "Rental Request Rejected",
          body: `Unfortunately, your rental request for ${brand} ${model} has been rejected.`,
          type: "rental_rejected",
          relatedEntityId: rentalId,
        });
        console.log(`✅ Notification result: ${result}`);
      } else if (status === "completed") {
        // Rental completed - remind to leave review
        console.log(`📤 Sending completion notification to user ${customerId}`);
        const result = await fcmService.sendAndSaveNotification(customerId, {
          title: "Rental Completed",
          body: `Your rental for ${brand} ${model} is complete. Please leave a review!`,
          type: "rental_completed",
          relatedEntityId: rentalId,
        });
        console.log(`✅ Notification result: ${result}`);
      } else {
        console.log(`ℹ️ No notification configured for status: ${status}`);
        console.log(`   Supported statuses for notifications: reserved, rejected, completed`);
      }
    } catch (notificationError) {
      console.error("❌ Error sending notification:", notificationError);
      console.error("   Stack:", notificationError.stack);
      // Don't fail the status update if notification fails
    }

    return updatedRental;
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
        COALESCE(SUM(r.total_price) FILTER (WHERE r.status = 'completed'), 0)::double precision as total_revenue,
        COALESCE(SUM(r.total_price) FILTER (WHERE r.status IN ('active', 'approved')), 0)::double precision as pending_revenue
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
