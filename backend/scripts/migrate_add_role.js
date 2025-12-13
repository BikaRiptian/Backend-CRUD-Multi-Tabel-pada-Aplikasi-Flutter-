const sqlite3 = require('sqlite3').verbose();
const DB = 'data/foodia.db';
const db = new sqlite3.Database(DB);

db.serialize(() => {
  db.all("PRAGMA table_info('users')", [], (err, rows) => {
    if (err) return console.error(err.message);
    const hasRole = rows.some(r => r.name === 'role');
    if (hasRole) {
      console.log('Role column already present.');
      db.close();
      return;
    }
    console.log('Role column missing. Adding column...');
    db.run("ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'customer'", [], function(err) {
      if (err) return console.error('Failed to add role column:', err.message);
      console.log('Added role column. Now updating admin role...');
      const adminEmail = process.env.ADMIN_EMAIL || 'admin@foodia.local';
      const adminRole = process.env.ADMIN_ROLE || 'admin';
      db.run('UPDATE users SET role = ? WHERE email = ?', [adminRole, adminEmail], function(err) {
        if (err) console.error('Error updating admin role:', err.message);
        else console.log('Admin role updated for', adminEmail);
        db.close();
      });
    });
  });
});
