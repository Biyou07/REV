const notificationsRepository = require("../services/notificationsService");

// Notifications Controller - Request/Response Layer
class NotificationsController {
  // GET /api/client/notifications
  // Get all notifications for the current user
  async getNotifications(req, res, next) {
    try {
      const userId = req.user.id; // From JWT token

      console.log(`🔔 GET NOTIFICATIONS - userId: ${userId}`);

      const notifications = await notificationsRepository.getNotificationsByUserId(userId);

      console.log(`✅ FOUND ${notifications.length} NOTIFICATIONS`);

      res.status(200).json({
        success: true,
        notifications,
      });
    } catch (error) {
      console.error("❌ ERROR getting notifications:", error);
      next(error);
    }
  }

  // PATCH /api/client/notifications/:id/read
  // Mark a notification as read
  async markAsRead(req, res, next) {
    try {
      const { id } = req.params;
      const userId = req.user.id;

      console.log(`🔔 MARK AS READ - notificationId: ${id}, userId: ${userId}`);

      // Verify notification exists and belongs to user
      const notification = await notificationsRepository.getNotificationById(id, userId);
      if (!notification) {
        return res.status(404).json({
          success: false,
          message: "Notification not found",
        });
      }

      // If already read, return success
      if (notification.is_read) {
        return res.status(200).json({
          success: true,
          message: "Notification already marked as read",
        });
      }

      const updated = await notificationsRepository.markAsRead(id, userId);

      console.log(`✅ NOTIFICATION MARKED AS READ: ${id}`);

      res.status(200).json({
        success: true,
        message: "Notification marked as read",
      });
    } catch (error) {
      console.error("❌ ERROR marking notification as read:", error);
      next(error);
    }
  }

  // PATCH /api/client/notifications/mark_all_read
  // Mark all notifications as read
  async markAllAsRead(req, res, next) {
    try {
      const userId = req.user.id;

      console.log(`🔔 MARK ALL AS READ - userId: ${userId}`);

      const updated = await notificationsRepository.markAllAsRead(userId);

      console.log(`✅ MARKED ${updated.length} NOTIFICATIONS AS READ`);

      res.status(200).json({
        success: true,
        message: `Marked ${updated.length} notifications as read`,
      });
    } catch (error) {
      console.error("❌ ERROR marking all notifications as read:", error);
      next(error);
    }
  }

  // DELETE /api/client/notifications/:id
  // Delete a single notification
  async deleteNotification(req, res, next) {
    try {
      const { id } = req.params;
      const userId = req.user.id;

      console.log(`🗑️ DELETE NOTIFICATION - notificationId: ${id}, userId: ${userId}`);

      // Verify notification exists and belongs to user
      const notification = await notificationsRepository.getNotificationById(id, userId);
      if (!notification) {
        return res.status(404).json({
          success: false,
          message: "Notification not found",
        });
      }

      await notificationsRepository.deleteNotification(id, userId);

      console.log(`✅ NOTIFICATION DELETED: ${id}`);

      res.status(200).json({
        success: true,
        message: "Notification deleted successfully",
      });
    } catch (error) {
      console.error("❌ ERROR deleting notification:", error);
      next(error);
    }
  }

  // DELETE /api/client/notifications
  // Delete all notifications for the user
  async deleteAllNotifications(req, res, next) {
    try {
      const userId = req.user.id;

      console.log(`🗑️ DELETE ALL NOTIFICATIONS - userId: ${userId}`);

      const deleted = await notificationsRepository.deleteAllNotifications(userId);

      console.log(`✅ DELETED ${deleted.length} NOTIFICATIONS`);

      res.status(200).json({
        success: true,
        message: `Deleted ${deleted.length} notifications`,
      });
    } catch (error) {
      console.error("❌ ERROR deleting all notifications:", error);
      next(error);
    }
  }
}

module.exports = new NotificationsController();
