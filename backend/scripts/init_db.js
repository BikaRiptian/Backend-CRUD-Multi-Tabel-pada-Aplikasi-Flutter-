// Simple DB initializer for Foodia backend
// Usage: node scripts/init_db.js

const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });
const sqlite3 = require('sqlite3');
const bcrypt = require('bcrypt');

async function run() {
  try {
    const envPath = path.join(__dirname, '..', '.env');
    const envExamplePath = path.join(__dirname, '..', '.env.example');
    if (!fs.existsSync(envPath) && fs.existsSync(envExamplePath)) {
      console.warn('.env not found — falling back to .env.example for DB values.');
      require('dotenv').config({ path: envExamplePath });
    }

    const DB_FILE = process.env.DB_FILE || path.join(__dirname, '..', 'data', 'foodia.db');
    const sqlPath = path.join(__dirname, '..', 'src', 'db_init_sqlite.sql');
    if (!fs.existsSync(sqlPath)) {
      console.error('db_init_sqlite.sql not found at', sqlPath);
      process.exit(1);
    }

    const sql = fs.readFileSync(sqlPath, 'utf8');

    // ensure data directory
    const dataDir = path.dirname(DB_FILE);
    if (!fs.existsSync(dataDir)) fs.mkdirSync(dataDir, { recursive: true });

    console.log(`Initializing SQLite DB at ${DB_FILE}...`);
    const db = new sqlite3.Database(DB_FILE);

    db.serialize(() => {
      db.run('PRAGMA foreign_keys = ON;');
      db.exec(sql, (err) => {
        if (err) {
          console.error('Error executing SQL:', err.message);
          process.exit(1);
        }
        console.log('Database initialization script executed (SQLite).');

        // Create an admin user with hashed password if it doesn't exist
        const adminEmail = process.env.ADMIN_EMAIL || 'admin@foodia.local';
        const adminRole = process.env.ADMIN_ROLE || 'admin';
        const adminPassword = process.env.ADMIN_PASSWORD || 'admin123';
          db.get('SELECT id, password, role FROM users WHERE email = ?', [adminEmail], (err, row) => {
          if (err) {
            console.error('Error checking admin user:', err.message);
            db.close();
            process.exit(1);
          }
          if (row) {
              console.log('Admin user already exists:', adminEmail);
              // Always update password from env if provided (useful for dev).
              if (adminPassword) {
                bcrypt.hash(adminPassword, 10, (err, hash) => {
                  if (err) {
                    console.error('Error hashing admin password:', err.message);
                    db.close();
                    process.exit(1);
                  }
                  db.run('UPDATE users SET password = ? WHERE id = ?', [hash, row.id], function (err) {
                    if (err) {
                      console.error('Error updating admin password:', err.message);
                      db.close();
                      process.exit(1);
                    }
                    console.log('Updated admin password for:', adminEmail);
                    db.close();
                    console.log('Done.');
                  });
                });
                return;
              }
              db.close();
              console.log('Done.');
              return;
            }
          bcrypt.hash(adminPassword, 10, (err, hash) => {
            if (err) {
              console.error('Error hashing admin password:', err.message);
              db.close();
              process.exit(1);
            }
            db.run('INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)', ['Admin', adminEmail, hash, adminRole], function (err) {
              if (err) {
                console.error('Error creating admin user:', err.message);
                db.close();
                process.exit(1);
              }
              console.log('Created admin user:', adminEmail);
              console.log('Admin password (plain):', process.env.ADMIN_PASSWORD ? 'from env' : adminPassword);
              db.close();
              console.log('Done.');
            });
          });
        });
      });
    });
  } catch (err) {
    console.error('Error initializing DB:', err.message || err);
    process.exit(1);
  }
}

run();
