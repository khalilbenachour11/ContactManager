const express = require('express');
const { query } = require('../db');

const router = express.Router();

router.post('/register', async (req, res, next) => {
  try {
    const { name, email, password } = req.body;
    if (!name || !email || !password) {
      return res.status(400).json({ error: 'name, email, password required' });
    }

    const forbidden = /[ ,;<>]/;
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (forbidden.test(email) || !emailRegex.test(email)) {
      return res
        .status(400)
        .json({ error: 'Email invalide (format ou caractères interdits)' });
    }

    const exists = await query('SELECT 1 FROM app_user WHERE email = $1', [email]);
    if (exists.rows.length) {
      return res.status(409).json({ error: 'Email already used' });
    }

    const { rows } = await query(
      `INSERT INTO app_user (name, email, password_hash)
       VALUES ($1, $2, $3)
       RETURNING id, name, email`,
      [name, email, password]
    );

    res.status(201).json(rows[0]);
  } catch (err) {
    next(err);
  }
});

router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ error: 'email and password required' });
    }

    const forbidden = /[ ,;<>]/;
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (forbidden.test(email) || !emailRegex.test(email)) {
      return res
        .status(400)
        .json({ error: 'Email invalide (format ou caractères interdits)' });
    }

    const { rows } = await query(
      `SELECT id, name, email FROM app_user
       WHERE email = $1 AND password_hash = $2`,
      [email, password]
    );

    if (!rows.length) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    res.json(rows[0]);
  } catch (err) {
    next(err);
  }
});

module.exports = router;

