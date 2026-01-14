-- Migration: Add trigger to automatically update car availability_status based on rental status
-- Created: 2026-01-12

-- Function to update car availability when rental status changes
CREATE OR REPLACE FUNCTION update_car_availability()
RETURNS TRIGGER AS $$
BEGIN
  -- Update car availability_status based on the rental status
  IF NEW.status = 'reserved' THEN
    UPDATE cars 
    SET availability_status = 'reserved', updated_at = NOW()
    WHERE id = NEW.car_id;
    
  ELSIF NEW.status = 'rented' THEN
    UPDATE cars 
    SET availability_status = 'rented', updated_at = NOW()
    WHERE id = NEW.car_id;
    
  ELSIF NEW.status IN ('completed', 'cancelled', 'rejected') THEN
    -- When rental is completed, cancelled, or rejected, check if there are other active rentals
    -- If no other active rentals, set car back to available
    UPDATE cars 
    SET availability_status = CASE 
      WHEN EXISTS (
        SELECT 1 FROM rentals 
        WHERE car_id = NEW.car_id 
        AND id != NEW.id 
        AND status IN ('reserved', 'rented')
      ) THEN availability_status  -- Keep current status if there are other active rentals
      ELSE 'available'  -- Set to available if no other active rentals
    END,
    updated_at = NOW()
    WHERE id = NEW.car_id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger on rentals table
DROP TRIGGER IF EXISTS trigger_update_car_availability ON rentals;

CREATE TRIGGER trigger_update_car_availability
AFTER INSERT OR UPDATE OF status ON rentals
FOR EACH ROW
EXECUTE FUNCTION update_car_availability();

-- Also update existing rentals to sync car availability
UPDATE cars c
SET availability_status = CASE 
  WHEN EXISTS (
    SELECT 1 FROM rentals r 
    WHERE r.car_id = c.id 
    AND r.status = 'rented'
    ORDER BY r.updated_at DESC
    LIMIT 1
  ) THEN 'rented'
  WHEN EXISTS (
    SELECT 1 FROM rentals r 
    WHERE r.car_id = c.id 
    AND r.status = 'reserved'
    ORDER BY r.updated_at DESC
    LIMIT 1
  ) THEN 'reserved'
  ELSE 'available'
END,
updated_at = NOW()
WHERE c.id IN (SELECT DISTINCT car_id FROM rentals);

COMMENT ON FUNCTION update_car_availability() IS 'Automatically updates car availability_status when rental status changes';
COMMENT ON TRIGGER trigger_update_car_availability ON rentals IS 'Trigger to sync car availability with rental status';
