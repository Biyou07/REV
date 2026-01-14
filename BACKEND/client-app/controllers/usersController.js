const authService = require("../services/authService");

// User Controller - Request/Response Layer
// Handles HTTP requests and sends responses
class UsersController {
  // POST /api/client/users/register
  // Signup endpoint - Create new customer or agency account
  async register(req, res, next) {
    try {
      const {
        first_name,
        last_name,
        email,
        password,
        phone,
        license_number,
        role,
        agency_name,
        address,
      } = req.body;

      // Call service to handle business logic
      const result = await authService.signup({
        first_name,
        last_name,
        email,
        password,
        phone,
        license_number,
        role,
        agency_name,
        address,
      });

      // Send success response (201 Created)
      res.status(201).json(result);
    } catch (error) {
      // Pass error to error handling middleware
      next(error);
    }
  }

  // POST /api/client/users/login
  // Signin endpoint - Authenticate user
  async login(req, res, next) {
    try {
      const { email, password, role } = req.body;

      // Call service to handle authentication with role filtering
      const result = await authService.signin({ email, password, role });

      // Send success response (200 OK)
      res.status(200).json(result);
    } catch (error) {
      // Pass error to error handling middleware
      next(error);
    }
  }

  // GET /api/client/users/email-exists?email=user@example.com
  // Check if email exists (for frontend validation)
  async checkEmailExists(req, res, next) {
    try {
      const { email } = req.query;

      if (!email) {
        return res.status(400).json({
          success: false,
          message: "Email parameter is required",
        });
      }

      const exists = await authService.checkEmailExists(email);

      res.status(200).json({
        exists,
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/users/:id
  // Get user profile by ID
  async getUserById(req, res, next) {
    try {
      const { id } = req.params;

      const user = await authService.getUserById(id);

      res.status(200).json(user);
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/client/users/:id
  // Update user profile
  async updateUser(req, res, next) {
    try {
      const { id } = req.params;
      const { first_name, last_name, phone, license_number } = req.body;

      console.log("📝 UPDATE: User profile update requested");
      console.log("👤 User ID:", id);
      console.log("📦 Data:", { first_name, last_name, phone, license_number });

      // Verify the user is updating their own profile
      if (req.user.id !== id) {
        return res.status(403).json({
          success: false,
          message: "Unauthorized to update this profile",
        });
      }

      // Get userRepository from authService
      const userRepository = require("../services/usersService");

      // Update user profile
      const updatedUser = await userRepository.updateUser(id, {
        first_name,
        last_name,
        phone,
        license_number,
      });

      if (!updatedUser) {
        return res.status(404).json({
          success: false,
          message: "User not found",
        });
      }

      console.log("✅ UPDATE: Profile updated successfully");

      res.status(200).json({
        success: true,
        message: "Profile updated successfully",
        data: {
          id: updatedUser.id,
          first_name: updatedUser.first_name,
          last_name: updatedUser.last_name,
          email: updatedUser.email,
          phone: updatedUser.phone,
          license_number: updatedUser.license_number,
          role: updatedUser.role,
        },
      });
    } catch (error) {
      console.error("❌ UPDATE ERROR:", error.message);
      next(error);
    }
  }

  // PUT /api/client/users/:id/password
  // Change user password
  async changePassword(req, res, next) {
    try {
      const { id } = req.params;
      const { currentPassword, newPassword } = req.body;

      // Call service to handle password change logic
      await authService.changePassword({
        userId: id,
        currentPassword,
        newPassword,
      });

      // Send success response
      res.status(200).json({
        success: true,
        message: "Password changed successfully",
      });
    } catch (error) {
      // Pass error to error handling middleware
      next(error);
    }
  }

  // POST /api/client/users/fcm-token
  // Update FCM token for push notifications
  async updateFcmToken(req, res, next) {
    try {
      console.log('═══════════════════════════════════════════════════════════');
      console.log('📱 FCM TOKEN UPDATE REQUEST RECEIVED');
      console.log('═══════════════════════════════════════════════════════════');
      console.log(`⏰ Timestamp: ${new Date().toISOString()}`);
      console.log(`🌐 Method: ${req.method}`);
      console.log(`📍 URL: ${req.originalUrl}`);
      console.log(`👤 Authenticated User ID: ${req.user?.id || 'NOT FOUND'}`);
      console.log(`📦 Request Body:`, JSON.stringify(req.body, null, 2));
      console.log(`🔑 Headers - Authorization: ${req.headers.authorization ? 'Present' : 'Missing'}`);
      console.log(`🔑 Headers - Content-Type: ${req.headers['content-type'] || 'Missing'}`);
      
      const userId = req.user.id;
      const { fcm_token } = req.body;

      console.log(`\n📋 Processing FCM Token Update:`);
      console.log(`   User ID: ${userId}`);
      console.log(`   Token received: ${fcm_token ? `${fcm_token.substring(0, 20)}... (length: ${fcm_token.length})` : 'NULL'}`);

      if (!fcm_token) {
        console.log('❌ VALIDATION FAILED: FCM token is missing in request body');
        return res.status(400).json({
          success: false,
          message: "FCM token is required",
        });
      }

      if (typeof fcm_token !== 'string' || fcm_token.trim().length === 0) {
        console.log('❌ VALIDATION FAILED: FCM token is invalid (empty or not a string)');
        return res.status(400).json({
          success: false,
          message: "FCM token must be a non-empty string",
        });
      }

      console.log(`\n💾 Calling usersService.updateFcmToken...`);
      const userRepository = require("../services/usersService");
      const result = await userRepository.updateFcmToken(userId, fcm_token);

      console.log(`\n✅ FCM TOKEN UPDATE SUCCESSFUL`);
      console.log(`   User ID: ${userId}`);
      console.log(`   Updated User Email: ${result.email || 'N/A'}`);
      console.log(`   Token saved: ${result.fcm_token ? 'Yes' : 'No'}`);
      console.log(`═══════════════════════════════════════════════════════════\n`);

      res.status(200).json({
        success: true,
        message: "FCM token updated successfully",
      });
    } catch (error) {
      console.error('\n❌ FCM TOKEN UPDATE ERROR');
      console.error('═══════════════════════════════════════════════════════════');
      console.error(`   Error message: ${error.message}`);
      console.error(`   Error stack: ${error.stack}`);
      console.error(`   User ID: ${req.user?.id || 'NOT FOUND'}`);
      console.error(`═══════════════════════════════════════════════════════════\n`);
      next(error);
    }
  }
}

module.exports = new UsersController();
