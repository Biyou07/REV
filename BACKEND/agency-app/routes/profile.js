// Agency app - Agency profile routes
const express = require("express");
const router = express.Router();
const agencyController = require("../controllers/agencyController");
const authMiddleware = require("../middlewares/authMiddleware");

// All routes require authentication
router.use(authMiddleware);

// GET /api/agency/profile - Get current agency profile
router.get("/", agencyController.getProfile);

// PUT /api/agency/profile - Update agency profile
router.put("/", agencyController.updateProfile);

// POST /api/agency/profile/change-password - Change password
router.post("/change-password", agencyController.changePassword);

module.exports = router;
