const pool = require("../../config/db");
const fcmService = require("./fcmService");

/**
 * Rental Notification Scheduler Service
 * Checks for rental events and sends notifications
 * Should be run periodically (e.g., every hour via cron job)
 */
class RentalNotificationScheduler {
  /**
   * Check for rentals that need notifications
   * 1. 24 hours before return date (status = 'rented')
   * 2. Return date reached but car not returned (status still 'rented')
   */
  async checkRentalNotifications() {
    console.log("🔔 Checking rental notifications...");

    try {
      await this.check24HourReminder();
      await this.checkOverdueRentals();
      console.log("✅ Rental notification check complete");
    } catch (error) {
      console.error("❌ Error checking rental notifications:", error);
    }
  }

  /**
   * Check for rentals with 24 hours remaining until return date
   */
  async check24HourReminder() {
    try {
      const query = `
        SELECT 
          r.id,
          r.customer_id,
          r.end_date,
          c.brand,
          c.model
        FROM rentals r
        JOIN cars c ON r.car_id = c.id
        WHERE r.status = 'rented'
          AND r.end_date::date = (CURRENT_DATE + INTERVAL '1 day')
          AND NOT EXISTS (
            SELECT 1 FROM notifications n
            WHERE n.user_id = r.customer_id
              AND n.related_entity_id = r.id
              AND n.type = 'rental_24h_reminder'
          )
      `;

      const result = await pool.query(query);
      const rentals = result.rows;

      console.log(`📋 Found ${rentals.length} rentals needing 24h reminder`);

      for (const rental of rentals) {
        try {
          await fcmService.sendAndSaveNotification(rental.customer_id, {
            title: "Return Reminder",
            body: `Your rental for ${rental.brand} ${rental.model} is due tomorrow. Please prepare for return.`,
            type: "rental_24h_reminder",
            relatedEntityId: rental.id,
          });
          console.log(`✅ Sent 24h reminder for rental ${rental.id}`);
        } catch (error) {
          console.error(
            `❌ Error sending 24h reminder for rental ${rental.id}:`,
            error
          );
        }
      }
    } catch (error) {
      console.error("❌ Error checking 24h reminders:", error);
    }
  }

  /**
   * Check for overdue rentals (return date passed but status still 'rented')
   */
  async checkOverdueRentals() {
    try {
      const query = `
        SELECT 
          r.id,
          r.customer_id,
          r.end_date,
          c.brand,
          c.model
        FROM rentals r
        JOIN cars c ON r.car_id = c.id
        WHERE r.status = 'rented'
          AND r.end_date::date < CURRENT_DATE
          AND NOT EXISTS (
            SELECT 1 FROM notifications n
            WHERE n.user_id = r.customer_id
              AND n.related_entity_id = r.id
              AND n.type = 'rental_overdue'
              AND n.created_at::date = CURRENT_DATE
          )
      `;

      const result = await pool.query(query);
      const rentals = result.rows;

      console.log(`📋 Found ${rentals.length} overdue rentals`);

      for (const rental of rentals) {
        try {
          await fcmService.sendAndSaveNotification(rental.customer_id, {
            title: "Overdue Rental ⚠️",
            body: `Your rental for ${rental.brand} ${
              rental.model
            } was due on ${new Date(
              rental.end_date
            ).toLocaleDateString()}. Please return the vehicle.`,
            type: "rental_overdue",
            relatedEntityId: rental.id,
          });
          console.log(`✅ Sent overdue notification for rental ${rental.id}`);
        } catch (error) {
          console.error(
            `❌ Error sending overdue notification for rental ${rental.id}:`,
            error
          );
        }
      }
    } catch (error) {
      console.error("❌ Error checking overdue rentals:", error);
    }
  }
}

module.exports = new RentalNotificationScheduler();
