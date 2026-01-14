const express = require("express");
const router = express.Router();
const usersController = require("../controllers/usersController");
const { authenticate } = require("../middlewares/auth");

// Public routes (no authentication required)

// POST /api/client/users/register - Signup new customer
router.post("/register", usersController.register);

// POST /api/client/users/login - Signin existing customer
router.post("/login", usersController.login);

// GET /api/client/users/email-exists - Check if email exists
router.get("/email-exists", usersController.checkEmailExists);

// Protected routes (authentication required)

// GET /api/client/users/:id - Get user profile
router.get("/:id", authenticate, usersController.getUserById);

// PUT /api/client/users/:id - Update user profile
router.put("/:id", authenticate, usersController.updateUser);

// PUT /api/client/users/:id/password - Change password
router.put("/:id/password", authenticate, usersController.changePassword);

// POST /api/client/users/fcm-token - Update FCM token
router.post("/fcm-token", authenticate, usersController.updateFcmToken);

module.exports = router;
