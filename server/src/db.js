const { Pool } = require('pg');

const connectionString = process.env.DATABASE_URL;

const pool = new Pool({
  connectionString,
  ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false,
});

pool.on('error', (err) => {
  console.error('Unexpected PostgreSQL error', err);
});

const query = (text, params) => pool.query(text, params);

const ensureConnected = async () => {
  await pool.query('SELECT 1');
};

module.exports = { pool, query, ensureConnected };


