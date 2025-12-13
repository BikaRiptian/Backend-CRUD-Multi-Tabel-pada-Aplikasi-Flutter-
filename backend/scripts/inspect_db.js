const sqlite3 = require('sqlite3').verbose();
const DB = 'data/foodia.db';
const db = new sqlite3.Database(DB);

db.serialize(() => {
  db.all("PRAGMA table_info('users')", [], (err, rows) => {
    if (err) return console.error(err.message);
    console.log('users table info:');
    console.log(rows);
  });
  db.get('SELECT id, email, role FROM users LIMIT 1', (err, row) => {
    if (err) return console.error(err.message);
    console.log('one user row:', row);
  });
});

db.close();
