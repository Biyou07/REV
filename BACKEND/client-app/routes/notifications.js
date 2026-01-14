const express = require("express");
const router = express.Router();
const notificationsController = require("../controllers/notificationsController");
const { authenticate } = require("../middlewares/auth");

// All notifications routes require authentication

// GET /api/client/notifications - Get all notifications for user
router.get("/", authenticate, notificationsController.getNotifications);

// PATCH /api/client/notifications/mark_all_read - Mark all notifications as read
// IMPORTANT: This must come before /:id routes to avoid route conflicts
router.patch("/mark_all_read", authenticate, notificationsController.markAllAsRead);

// DELETE /api/client/notifications - Delete all notifications
// IMPORTANT: This must come before /:id routes to avoid route conflicts
router.delete("/", authenticate, notificationsController.deleteAllNotifications);

// PATCH /api/client/notifications/:id/read - Mark a notification as read
router.patch("/:id/read", authenticate, notificationsController.markAsRead);

// DELETE /api/client/notifications/:id - Delete a single notification
router.delete("/:id", authenticate, notificationsController.deleteNotification);

module.exports = router;
