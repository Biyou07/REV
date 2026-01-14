// Agency app - Car management routes
// Routes: POST /cars, GET /cars, GET /cars/:id, PUT /cars/:id, DELETE /cars/:id

const express = require("express");
const router = express.Router();
const carsController = require("../controllers/carsController");
const { authenticate } = require("../middlewares/auth");

// All car routes require authentication
router.use(authenticate);

// POST /api/agency/cars
router.post("/", carsController.createCar);

// GET /api/agency/cars
router.get("/", carsController.getCars);

// GET /api/agency/cars/:id
router.get("/:id", carsController.getCarById);

// PUT /api/agency/cars/:id
router.put("/:id", carsController.updateCar);

// POST /api/agency/cars/:id/images
const upload = require("../../shared/middleware/upload");
router.post("/:id/images", upload.array("images", 10), carsController.uploadCarImages);

// DELETE /api/agency/cars/:id
router.delete("/:id", carsController.deleteCar);

module.exports = router;
