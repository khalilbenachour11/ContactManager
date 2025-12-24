require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const { ensureConnected } = require('./db');
const contactsRouter = require('./routes/contacts');
const authRouter = require('./routes/auth');
const uploadRouter = require('./routes/upload');

const app = express();
const port = process.env.PORT || 3001;

const allowedOrigins = (process.env.CORS_ORIGINS || '')
  .split(',')
  .map((v) => v.trim())
  .filter(Boolean);

app.use(
  cors(
    process.env.CORS_ORIGINS === '*'
      ? {}
      : allowedOrigins.length
        ? { origin: allowedOrigins }
        : {}
  )
);

// Serve uploaded images statically (before json parser)
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// JSON parser (but not for multipart/form-data)
app.use(express.json());

app.get('/health', async (req, res) => {
  res.json({ status: 'ok' });
});

app.use('/api/auth', authRouter);
app.use('/api/contacts', contactsRouter);
app.use('/api/upload', uploadRouter);

// Basic error handler
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  console.error('Error:', err);
  console.error('Stack:', err.stack);
  const status = err.status || err.statusCode || 500;
  const message = err.message || 'Unexpected error';
  res.status(status).json({ error: message });
});

ensureConnected()
  .then(() => {
    app.listen(port, () => {
      console.log(`Server listening on http://localhost:${port}`);
    });
  })
  .catch((err) => {
    console.error('Failed to connect to database', err);
    process.exit(1);
  });

