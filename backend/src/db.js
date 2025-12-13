const fs = require('fs');
const path = require('path');
const sqlite3 = require('sqlite3').verbose();
require('dotenv').config();

const DB_FILE = process.env.DB_FILE || path.join(__dirname, '..', 'data', 'foodia.db');

// ensure data dir exists
const dataDir = path.dirname(DB_FILE);
if (!fs.existsSync(dataDir)) fs.mkdirSync(dataDir, { recursive: true });

const db = new sqlite3.Database(DB_FILE, (err) => {
  if (err) {
    console.error('Failed to open SQLite DB:', err.message);
  } else {
    db.run('PRAGMA foreign_keys = ON;');
  }
});

// simple execute helper to mimic mysql2's execute returning [rows]
function execute(sql, params = []) {
  return new Promise((resolve, reject) => {
    const trimmed = sql.trim().toUpperCase();
    if (trimmed.startsWith('SELECT')) {
      db.all(sql, params, (err, rows) => {
        if (err) return reject(err);
        return resolve([rows]);
      });
    } else {
      db.run(sql, params, function (err) {
        if (err) return reject(err);
        return resolve([{ insertId: this.lastID, affectedRows: this.changes }]);
      });
    }
  });
}

module.exports = { execute, db };
