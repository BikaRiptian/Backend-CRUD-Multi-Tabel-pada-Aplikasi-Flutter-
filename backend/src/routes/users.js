const express = require('express');
const router = express.Router();
const pool = require('../db');
const auth = require('../middleware/auth');
const ensureRole = require('../middleware/ensureRole');

// GET profile (protected) - only for customers
router.get('/profile', auth, ensureRole('customer'), async (req, res) => {
  try {
      const [rows] = await pool.execute('SELECT id, name, email, role FROM users WHERE id = ?', [req.user.id]);
    if (!rows.length) return res.status(404).json({ message: 'Not found' });
    return res.json(rows[0]);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

// Update profile (protected) - only for customers
router.put('/profile', auth, ensureRole('customer'), async (req, res) => {
  const { name, email, password } = req.body;
  if (!name || !email) return res.status(400).json({ message: 'Missing fields' });
  try {
    // check if email already used by other user
    const [rows] = await pool.execute('SELECT id FROM users WHERE email = ? AND id != ?', [email, req.user.id]);
    if (rows.length) return res.status(400).json({ message: 'Email already in use' });
    let hashed = null;
    if (password && password.length > 0) {
      const bcrypt = require('bcrypt');
      hashed = await bcrypt.hash(password, 10);
    }
    if (hashed) {
      await pool.execute('UPDATE users SET name = ?, email = ?, password = ? WHERE id = ?', [name, email, hashed, req.user.id]);
    } else {
      await pool.execute('UPDATE users SET name = ?, email = ? WHERE id = ?', [name, email, req.user.id]);
    }
    const [u] = await pool.execute('SELECT id, name, email, role FROM users WHERE id = ?', [req.user.id]);
    return res.json(u[0]);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

// Delete profile (protected) - only for customers
router.delete('/profile', auth, ensureRole('customer'), async (req, res) => {
  try {
    // revoke current token for safety
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1];
    if (token) await pool.execute('INSERT OR IGNORE INTO revoked_tokens (token) VALUES (?)', [token]);
    await pool.execute('DELETE FROM users WHERE id = ?', [req.user.id]);
    return res.json({ message: 'Deleted' });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
