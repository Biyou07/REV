// Agency app - Authentication middleware
// Verifies JWT tokens and ensures agency role access

const jwt = require("jsonwebtoken");
const config = require("../../config");

// Authentication Middleware
// Verifies JWT token and ensures user has agency role
async function authenticate(req, res, next) {
  try {
    // Get token from Authorization header
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return res.status(401).json({
        success: false,
        message: "No token provided",
      });
    }

    // Extract token
    const token = authHeader.substring(7); // Remove 'Bearer ' prefix

    // Verify token
    const decoded = jwt.verify(token, config.jwt.secret);

    // Check if user has agency role
    if (decoded.role !== "agency") {
      return res.status(403).json({
        success: false,
        message: "Access denied. Agency role required.",
      });
    }

    // Attach user info to request
    req.user = decoded;

    next();
  } catch (error) {
    if (error.name === "JsonWebTokenError") {
      return res.status(401).json({
        success: false,
        message: "Invalid token",
      });
    }
    if (error.name === "TokenExpiredError") {
      return res.status(401).json({
        success: false,
        message: "Token expired",
      });
    }
    return res.status(401).json({
      success: false,
      message: "Authentication failed",
    });
  }
}

module.exports = { authenticate };
