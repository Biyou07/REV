const admin = require('firebase-admin');
const pool = require('../../config/db');

/**
 * Firebase Cloud Messaging Service
 * Handles sending push notifications via FCM
 */
class FCMService {
  constructor() {
    // Initialize Firebase Admin SDK if not already initialized
    if (!admin.apps.length) {
      try {
        const path = require('path');
        const fs = require('fs');
        
        // Try to load service account from JSON file in backend folder
        let serviceAccount = null;
        
        // First, try environment variable
        if (process.env.FIREBASE_SERVICE_ACCOUNT) {
          try {
            serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
            console.log('✅ Loaded Firebase service account from environment variable');
          } catch (e) {
            console.warn('⚠️ Failed to parse FIREBASE_SERVICE_ACCOUNT from env:', e.message);
          }
        }
        
        // If not in env, try to find JSON file in backend folder
        if (!serviceAccount) {
          const backendDir = path.join(__dirname, '../../');
          const possibleFiles = [
            path.join(backendDir, 'revv-c81a9-8ccdd5358837.json'), // Your specific file
            path.join(backendDir, 'firebase-service-account.json'),
            path.join(backendDir, 'service-account-key.json'),
            path.join(backendDir, 'google-services.json'),
          ];
          
          for (const filePath of possibleFiles) {
            if (fs.existsSync(filePath)) {
              try {
                const fileContent = fs.readFileSync(filePath, 'utf8');
                serviceAccount = JSON.parse(fileContent);
                console.log(`✅ Loaded Firebase service account from: ${path.basename(filePath)}`);
                break;
              } catch (e) {
                console.warn(`⚠️ Failed to parse ${path.basename(filePath)}:`, e.message);
              }
            }
          }
        }

        if (serviceAccount) {
          admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
          });
          console.log('✅ Firebase Admin SDK initialized successfully');
        } else {
          console.warn('⚠️ Firebase service account not found. FCM notifications will not work.');
          console.warn('   Place your service account JSON file in the BACKEND folder or set FIREBASE_SERVICE_ACCOUNT env var');
        }
      } catch (error) {
        console.error('❌ Error initializing Firebase Admin SDK:', error);
      }
    }
  }

  /**
   * Send notification to a single user by user ID
   * @param {string} userId - User UUID
   * @param {Object} notification - Notification object with title, body, data
   * @returns {Promise<boolean>} - Success status
   */
  async sendNotificationToUser(userId, notification) {
    try {
      // Get FCM token from database
      const result = await pool.query(
        'SELECT fcm_token FROM users WHERE id = $1 AND fcm_token IS NOT NULL',
        [userId]
      );

      if (result.rows.length === 0 || !result.rows[0].fcm_token) {
        console.log(`⚠️ No FCM token found for user ${userId}`);
        console.log(`   User needs to log in on mobile app to register FCM token`);
        return false;
      }

      const fcmToken = result.rows[0].fcm_token;
      console.log(`📱 Sending notification to FCM token: ${fcmToken.substring(0, 20)}...`);

      // Send notification
      return await this.sendNotificationToToken(fcmToken, notification);
    } catch (error) {
      console.error(`❌ Error sending notification to user ${userId}:`, error);
      return false;
    }
  }

  /**
   * Send notification to a specific FCM token
   * @param {string} token - FCM token
   * @param {Object} notification - Notification object
   * @returns {Promise<boolean>} - Success status
   */
  async sendNotificationToToken(token, notification) {
    try {
      if (!admin.apps.length) {
        console.warn('⚠️ Firebase Admin SDK not initialized');
        return false;
      }

      // For background/terminated notifications, we need both notification and data fields
      const message = {
        token: token,
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: {
          ...notification.data,
          // Ensure related_entity_id is included for navigation
          related_entity_id: notification.data?.related_entity_id || '',
          type: notification.data?.type || 'general',
          // Add click_action for Android background notifications
          click_action: 'FLUTTER_NOTIFICATION_CLICK',
        },
        android: {
          priority: 'high',
          notification: {
            sound: 'default',
            channelId: 'rev_notifications',
            // Ensure notification shows even when app is closed
            priority: 'high',
            visibility: 'public',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
              badge: 1,
              // Ensure notification shows even when app is closed
              contentAvailable: true,
              mutableContent: true,
            },
          },
          // Headers for background notifications
          headers: {
            'apns-priority': '10', // High priority for background delivery
          },
        },
        // Web push configuration (if needed)
        webpush: {
          notification: {
            title: notification.title,
            body: notification.body,
          },
        },
      };

      console.log(`📤 Sending FCM message to token: ${token.substring(0, 20)}...`);
      console.log(`   Title: ${notification.title}`);
      console.log(`   Body: ${notification.body}`);
      console.log(`   Data: ${JSON.stringify(message.data)}`);
      
      const response = await admin.messaging().send(message);
      console.log(`✅ FCM notification sent successfully: ${response}`);
      console.log(`   Message ID: ${response}`);
      return true;
    } catch (error) {
      console.error('❌ Error sending FCM notification:', error);
      
      // Handle invalid token errors
      if (error.code === 'messaging/invalid-registration-token' || 
          error.code === 'messaging/registration-token-not-registered') {
        // Remove invalid token from database
        await this.removeInvalidToken(token);
      }
      
      return false;
    }
  }

  /**
   * Remove invalid FCM token from database
   * @param {string} token - Invalid FCM token
   */
  async removeInvalidToken(token) {
    try {
      await pool.query(
        'UPDATE users SET fcm_token = NULL WHERE fcm_token = $1',
        [token]
      );
      console.log('🗑️ Removed invalid FCM token from database');
    } catch (error) {
      console.error('❌ Error removing invalid token:', error);
    }
  }

  /**
   * Send notification and save to database
   * @param {string} userId - User UUID
   * @param {Object} notificationData - Notification data
   * @returns {Promise<boolean>} - Success status
   */
  async sendAndSaveNotification(userId, notificationData) {
    try {
      console.log(`💾 Saving notification to database for user ${userId}`);
      console.log(`   Title: ${notificationData.title}`);
      console.log(`   Type: ${notificationData.type}`);
      console.log(`   Related Entity ID: ${notificationData.relatedEntityId}`);
      
      // Save notification to database first
      const notificationsRepo = require('../../client-app/services/notificationsService');
      const savedNotification = await notificationsRepo.createNotification({
        userId,
        title: notificationData.title,
        message: notificationData.body,
        type: notificationData.type || 'general',
        relatedEntityId: notificationData.relatedEntityId || null,
      });
      
      console.log(`✅ Notification saved to database with ID: ${savedNotification.id}`);

      // Send FCM notification
      console.log(`📱 Attempting to send FCM notification...`);
      const sent = await this.sendNotificationToUser(userId, {
        title: notificationData.title,
        body: notificationData.body,
        data: {
          type: notificationData.type || 'general',
          related_entity_id: notificationData.relatedEntityId || '',
        },
      });

      if (sent) {
        console.log(`✅ FCM notification sent successfully`);
      } else {
        console.log(`⚠️ FCM notification failed to send, but notification saved to DB`);
      }

      return sent;
    } catch (error) {
      console.error('❌ Error in sendAndSaveNotification:', error);
      console.error('   Error message:', error.message);
      console.error('   Error stack:', error.stack);
      return false;
    }
  }
}

module.exports = new FCMService();
