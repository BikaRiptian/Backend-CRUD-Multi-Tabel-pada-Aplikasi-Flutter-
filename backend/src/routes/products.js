const express = require('express');
const router = express.Router();
const pool = require('../db');
const auth = require('../middleware/auth');

// GET products (list)
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.execute('SELECT p.id, p.name, p.description, p.price, u.id as userId, u.name as userName FROM products p JOIN users u ON p.user_id = u.id');
    return res.json(rows);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

// GET product detail by id
router.get('/:id', async (req, res) => {
  const id = req.params.id;
  try {
    const [rows] = await pool.execute('SELECT p.id, p.name, p.description, p.price, u.id as userId, u.name as userName FROM products p JOIN users u ON p.user_id = u.id WHERE p.id = ?', [id]);
    if (!rows.length) return res.status(404).json({ message: 'Not found' });
    return res.json(rows[0]);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

// Create product (protected)
router.post('/', auth, async (req, res) => {
  const { name, description, price } = req.body;
  if (!name || !price) return res.status(400).json({ message: 'Missing fields' });
  try {
    const [result] = await pool.execute('INSERT INTO products (name, description, price, user_id) VALUES (?, ?, ?, ?)', [name, description || '', price, req.user.id]);
    const [rows] = await pool.execute('SELECT id, name, description, price FROM products WHERE id = ?', [result.insertId]);
    return res.status(201).json(rows[0]);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

// Update product (protected, only owner)
router.put('/:id', auth, async (req, res) => {
  const id = req.params.id;
  const { name, description, price } = req.body;
  try {
    // ensure product exists and owned by user
    const [rows] = await pool.execute('SELECT id, user_id FROM products WHERE id = ?', [id]);
    if (!rows.length) return res.status(404).json({ message: 'Not found' });
    if (rows[0].user_id !== req.user.id) return res.status(403).json({ message: 'Forbidden' });

    await pool.execute('UPDATE products SET name = ?, description = ?, price = ? WHERE id = ?', [name, description || '', price, id]);
    const [updated] = await pool.execute('SELECT id, name, description, price FROM products WHERE id = ?', [id]);
    return res.json(updated[0]);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

// Delete product (protected, only owner)
router.delete('/:id', auth, async (req, res) => {
  const id = req.params.id;
  try {
    const [rows] = await pool.execute('SELECT id, user_id FROM products WHERE id = ?', [id]);
    if (!rows.length) return res.status(404).json({ message: 'Not found' });
    if (rows[0].user_id !== req.user.id) return res.status(403).json({ message: 'Forbidden' });

    await pool.execute('DELETE FROM products WHERE id = ?', [id]);
    return res.json({ message: 'Deleted' });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
