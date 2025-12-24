const express = require('express');
const { query } = require('../db');

const router = express.Router();

const mapContact = (row) => ({
  id: row.id,
  userId: row.user_id,
  name: row.name,
  phone: row.phone,
  email: row.email,
  imageUrl: row.image_url,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

router.get('/', async (req, res, next) => {
  try {
    const userId = req.query.userId ? Number(req.query.userId) : null;
    const { rows } = await query(
      `SELECT * FROM contacts
       WHERE ($1::int IS NULL OR user_id = $1)
       ORDER BY id DESC`,
      [Number.isNaN(userId) ? null : userId]
    );
    res.json(rows.map(mapContact));
  } catch (err) {
    next(err);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    const { rows } = await query('SELECT * FROM contacts WHERE id = $1', [id]);
    if (!rows.length) {
      return res.status(404).json({ error: 'Contact not found' });
    }
    res.json(mapContact(rows[0]));
  } catch (err) {
    next(err);
  }
});

router.post('/', async (req, res, next) => {
  try {
    const { name, phone, email, imageUrl, userId } = req.body;
    console.log('Creating contact:', { name, phone, email, imageUrl, userId });
    
    if (!name || !phone) {
      return res.status(400).json({ error: 'name and phone are required' });
    }
    
    const { rows } = await query(
      `INSERT INTO contacts (user_id, name, phone, email, image_url)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [userId ?? null, name, phone, email ?? null, imageUrl ?? null]
    );
    
    console.log('Contact created successfully:', rows[0]);
    res.status(201).json(mapContact(rows[0]));
  } catch (err) {
    console.error('Error creating contact:', err);
    next(err);
  }
});

router.put('/:id', async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    const { name, phone, email, imageUrl } = req.body;
    if (!name || !phone) {
      return res.status(400).json({ error: 'name and phone are required' });
    }
    const { rows } = await query(
      `UPDATE contacts
       SET name = $1,
           phone = $2,
           email = $3,
           image_url = $4,
           updated_at = NOW()
       WHERE id = $5
       RETURNING *`,
      [name, phone, email ?? null, imageUrl ?? null, id]
    );
    if (!rows.length) {
      return res.status(404).json({ error: 'Contact not found' });
    }
    res.json(mapContact(rows[0]));
  } catch (err) {
    next(err);
  }
});

router.delete('/:id', async (req, res, next) => {
  try {
    const id = Number(req.params.id);
    const result = await query('DELETE FROM contacts WHERE id = $1', [id]);
    if (!result.rowCount) {
      return res.status(404).json({ error: 'Contact not found' });
    }
    res.status(204).end();
  } catch (err) {
    next(err);
  }
});

module.exports = router;

