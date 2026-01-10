// Agency app - Error handling middleware
// Centralized error handling for agency app routes

function errorHandler(err, req, res, next) {
  console.error("Error:", err);

  // Default error status and message
  const status = err.status || 500;
  const message = err.message || "Internal server error";

  // Build error response
  const errorResponse = {
    success: false,
    message,
  };

  // Include validation errors if present
  if (err.errors) {
    errorResponse.errors = err.errors;
  }

  // Send error response
  res.status(status).json(errorResponse);
}

module.exports = errorHandler;
