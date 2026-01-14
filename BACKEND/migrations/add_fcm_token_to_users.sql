-- Migration: Add FCM token column to users table
-- This allows storing Firebase Cloud Messaging tokens for push notifications

ALTER TABLE users
ADD COLUMN IF NOT EXISTS fcm_token TEXT;

-- Create index for faster lookups when sending notifications
CREATE INDEX IF NOT EXISTS idx_users_fcm_token ON users(fcm_token) WHERE fcm_token IS NOT NULL;

-- Add comment
COMMENT ON COLUMN users.fcm_token IS 'Firebase Cloud Messaging token for push notifications';
