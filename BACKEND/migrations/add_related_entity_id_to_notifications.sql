-- Migration: Add related_entity_id column to notifications table
-- This column references rentals.id and allows notifications to link to specific rentals

-- Add the column if it doesn't exist
ALTER TABLE notifications 
ADD COLUMN IF NOT EXISTS related_entity_id UUID;

-- Add foreign key constraint to rentals table
-- Note: This assumes rentals table exists. If you want to allow NULL or reference other entities,
-- you may want to make this constraint optional or use a different approach.
-- For now, we'll add it as a foreign key that can be NULL
ALTER TABLE notifications
ADD CONSTRAINT IF NOT EXISTS notifications_related_entity_id_fkey 
FOREIGN KEY (related_entity_id) REFERENCES rentals(id) ON DELETE SET NULL;

-- Add index for better query performance
CREATE INDEX IF NOT EXISTS idx_notifications_related_entity_id 
ON notifications(related_entity_id);

-- Add comment to document the column
COMMENT ON COLUMN notifications.related_entity_id IS 'References rentals.id - links notification to a specific rental';
