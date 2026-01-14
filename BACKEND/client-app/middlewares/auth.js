const authService = require("../services/authService");

// Authentication Middleware
// Verifies JWT token and attaches user info to request
async function authenticate(req, res, next) {
  try {
    // Log incoming request for FCM token endpoint
    if (req.path.includes('fcm-token') || req.originalUrl.includes('fcm-token')) {
      console.log('\n🔐 AUTH MIDDLEWARE: FCM Token Request');
      console.log(`   Path: ${req.path}`);
      console.log(`   Method: ${req.method}`);
      console.log(`   Authorization header: ${req.headers.authorization ? 'Present' : 'Missing'}`);
    }

    // Get token from Authorization header
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      if (req.path.includes('fcm-token') || req.originalUrl.includes('fcm-token')) {
        console.log('❌ AUTH MIDDLEWARE: No token provided for FCM endpoint');
      }
      return res.status(401).json({
        success: false,
        message: "No token provided",
      });
    }

    // Extract token
    const token = authHeader.substring(7); // Remove 'Bearer ' prefix

    // Verify token
    const decoded = authService.verifyToken(token);

    // Attach user info to request
    req.user = decoded;

    if (req.path.includes('fcm-token') || req.originalUrl.includes('fcm-token')) {
      console.log(`✅ AUTH MIDDLEWARE: Token verified for user ${decoded.id}`);
    }

    next();
  } catch (error) {
    if (req.path.includes('fcm-token') || req.originalUrl.includes('fcm-token')) {
      console.log(`❌ AUTH MIDDLEWARE: Token verification failed - ${error.message}`);
    }
    return res.status(401).json({
      success: false,
      message: "Invalid or expired token",
    });
  }
}

module.exports = { authenticate };
