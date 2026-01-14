const pool = require("../../config/db");

// Notifications Repository - Database Layer
// Handles all database queries for notifications table
class NotificationsRepository {
  // Get all notifications for a user, ordered by most recent first
  async getNotificationsByUserId(userId) {
    const query = `
      SELECT 
        id,
        user_id,
        title,
        message,
        type,
        is_read,
        created_at,
        related_entity_id
      FROM notifications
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

  // Get a single notification by ID
  async getNotificationById(notificationId, userId) {
    const query = `
      SELECT 
        id,
        user_id,
        title,
        message,
        type,
        is_read,
        created_at,
        related_entity_id
      FROM notifications
      WHERE id = $1 AND user_id = $2
    `;

    try {
      const result = await pool.query(query, [notificationId, userId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Mark a notification as read
  async markAsRead(notificationId, userId) {
    const query = `
      UPDATE notifications
      SET is_read = true
      WHERE id = $1 AND user_id = $2
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [notificationId, userId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Mark all notifications as read for a user
  async markAllAsRead(userId) {
    const query = `
      UPDATE notifications
      SET is_read = true
      WHERE user_id = $1 AND is_read = false
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rows;
    } catch (error) {
      throw error;
    }
  }

  // Delete a single notification
  async deleteNotification(notificationId, userId) {
    const query = `
      DELETE FROM notifications
      WHERE id = $1 AND user_id = $2
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [notificationId, userId]);
      return result.rows[0] || null;
    } catch (error) {
      throw error;
    }
  }

  // Delete all notifications for a user
  async deleteAllNotifications(userId) {
    const query = `
      DELETE FROM notifications
      WHERE user_id = $1
      RETURNING *
    `;

    try {
      const result = await pool.query(query, [userId]);
      return result.rows;
    } catch (error) {
      throw error;
    }
  }

  // Get count of unread notifications for a user
  async getUnreadCount(userId) {
    const query = `
      SELECT COUNT(*) as count
      FROM notifications
      WHERE user_id = $1 AND is_read = false
    `;

    try {
      const result = await pool.query(query, [userId]);
      return parseInt(result.rows[0].count, 10);
    } catch (error) {
      throw error;
    }
  }

  // Create a new notification
  async createNotification({ userId, title, message, type, relatedEntityId }) {
    const query = `
      INSERT INTO notifications (user_id, title, message, type, related_entity_id)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING *
    `;

    try {
      console.log(`📝 Creating notification in database:`);
      console.log(`   User ID: ${userId}`);
      console.log(`   Title: ${title}`);
      console.log(`   Message: ${message}`);
      console.log(`   Type: ${type}`);
      console.log(`   Related Entity ID: ${relatedEntityId}`);
      
      const result = await pool.query(query, [
        userId,
        title,
        message,
        type,
        relatedEntityId,
      ]);
      
      if (result.rows.length > 0) {
        console.log(`✅ Notification created successfully with ID: ${result.rows[0].id}`);
      } else {
        console.error(`❌ Notification creation returned no rows`);
      }
      
      return result.rows[0];
    } catch (error) {
      console.error(`❌ Database error creating notification:`, error);
      console.error(`   Error message: ${error.message}`);
      console.error(`   Error code: ${error.code}`);
      throw error;
    }
  }
}

module.exports = new NotificationsRepository();
