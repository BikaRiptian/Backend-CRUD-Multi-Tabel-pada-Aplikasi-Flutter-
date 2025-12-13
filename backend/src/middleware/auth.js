const jwt = require('jsonwebtoken');
require('dotenv').config();
const { execute } = require('../db');

// Middleware now checks revoked_tokens table in SQLite to support persistent revocation
async function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization;
  const token = authHeader && authHeader.split(' ')[1];
  if (!token) return res.status(401).json({ message: 'No token provided' });
  try {
    // check if token has been revoked
    const [revokedRows] = await execute('SELECT id FROM revoked_tokens WHERE token = ?', [token]);
    if (revokedRows && revokedRows.length) return res.status(401).json({ message: 'Token revoked' });

    const secret = process.env.JWT_SECRET || 'secret_example';
    const decoded = jwt.verify(token, secret);
    // ensure user still exists (protect against deleted accounts)
    const [userRows] = await execute('SELECT id FROM users WHERE id = ?', [decoded.id]);
    if (!userRows || !userRows.length) return res.status(401).json({ message: 'Invalid token' });
    req.user = decoded;
    next();
  } catch (err) {
    console.error(err);
    return res.status(401).json({ message: 'Invalid token' });
  }
}

module.exports = authMiddleware;
