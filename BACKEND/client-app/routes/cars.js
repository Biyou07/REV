// Client app - Car browsing routes
// Routes: GET /cars, GET /cars/:id, GET /cars/search, GET /cars/categories/:category

const express = require("express");
const router = express.Router();
const carsController = require("../controllers/carsController");
const { authenticate } = require("../middlewares/auth");

// All car routes require authentication
router.use(authenticate);

// GET /api/client/agencies
router.get("/agencies", carsController.getAllAgencies);

// GET /api/client/cars?category=event (optional)
router.get("/", carsController.getCars);

// GET /api/client/cars/search?q=bmw
router.get("/search", carsController.searchCars);

// GET /api/client/cars/category/event
router.get("/category/:category", carsController.getCarsByCategory);

// GET /api/client/cars/:id
router.get("/:id", carsController.getCarById);

module.exports = router;
