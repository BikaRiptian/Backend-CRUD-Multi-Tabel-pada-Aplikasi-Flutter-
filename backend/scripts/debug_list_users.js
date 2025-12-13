const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const DB_FILE = process.env.DB_FILE || path.join(__dirname, '..', 'data', 'foodia.db');
const db = new sqlite3.Database(DB_FILE, sqlite3.OPEN_READONLY, (err)=>{
  if(err) return console.error('DB open error', err.message);
  db.all('SELECT id, name, email, password FROM users', (err, rows)=>{
    if(err) return console.error('Query error', err.message);
    console.log('Users:', rows);
    db.close();
  });
});
