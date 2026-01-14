require("dotenv").config({ path: require("path").join(__dirname, "../.env") });
const pool = require("../config/db");
const rentalsService = require("../agency-app/services/rentalsService");
const notificationsRepo = require("../client-app/services/notificationsService");

async function ensureMigration() {
  console.log("Checking notifications table for related_entity_id column...");
  const q = `SELECT column_name FROM information_schema.columns WHERE table_name='notifications' AND column_name='related_entity_id'`;
  const res = await pool.query(q);
  if (res.rows.length === 0) {
    console.log("Applying migration: adding related_entity_id column...");
    const migrateSql = `ALTER TABLE notifications ADD COLUMN IF NOT EXISTS related_entity_id UUID; ALTER TABLE notifications ADD CONSTRAINT IF NOT EXISTS notifications_related_entity_id_fkey FOREIGN KEY (related_entity_id) REFERENCES rentals(id) ON DELETE SET NULL; CREATE INDEX IF NOT EXISTS idx_notifications_related_entity_id ON notifications(related_entity_id);`;
    await pool.query(migrateSql);
    console.log("Migration applied");
  } else {
    console.log("Migration already applied");
  }
}

async function findPendingRental() {
  const q = `
    SELECT r.id as rental_id, c.agency_id, r.customer_id
    FROM rentals r
    JOIN cars c ON r.car_id = c.id
    WHERE r.status = 'pending_approval'
    LIMIT 1
  `;
  const res = await pool.query(q);
  return res.rows[0] || null;
}

async function verifyNotification(rentalId, customerId) {
  const q = `SELECT * FROM notifications WHERE related_entity_id = $1 OR (user_id = $2 AND related_entity_id IS NULL) ORDER BY created_at DESC LIMIT 5`;
  const res = await pool.query(q, [rentalId, customerId]);
  return res.rows;
}

async function run() {
  try {
    await ensureMigration();

    const pending = await findPendingRental();
    if (!pending) {
      console.log("No pending_approval rental found. Exiting.");
      process.exit(0);
    }

    console.log("Found pending rental:", pending);

    // Call updateRentalStatus to simulate approval (maps 'approved' -> 'reserved')
    const rentalId = pending.rental_id;
    const agencyId = pending.agency_id;

    console.log(
      `Calling updateRentalStatus(${rentalId}, 'approved', ${agencyId})`
    );
    const updated = await rentalsService.updateRentalStatus(
      rentalId,
      "approved",
      agencyId
    );
    console.log("Update result:", updated);

    console.log("Waiting 1s for notification to be saved...");
    await new Promise((r) => setTimeout(r, 1000));

    const notes = await verifyNotification(rentalId, pending.customer_id);
    console.log("Notifications found:", notes.length);
    console.dir(notes, { depth: 4 });
  } catch (err) {
    console.error("Error running test flow:", err);
  } finally {
    await pool.end();
    process.exit(0);
  }
}

run();
