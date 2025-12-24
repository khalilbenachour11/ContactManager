const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const router = express.Router();

// Ensure uploads directory exists
const uploadsDir = path.join(__dirname, '../../uploads');
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

// Configure multer storage
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadsDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname);
    cb(null, `contact-${uniqueSuffix}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5MB max
  fileFilter: (req, file, cb) => {
    const allowedTypes = /jpeg|jpg|png|gif|webp/;
    const ext = path.extname(file.originalname).toLowerCase();
    const extname = allowedTypes.test(ext);
    
    // More permissive mimetype check (web browsers may send different mimetypes)
    const mimetype = file.mimetype && (
      file.mimetype.startsWith('image/') ||
      allowedTypes.test(file.mimetype)
    );
    
    console.log('File filter check:', {
      originalname: file.originalname,
      mimetype: file.mimetype,
      ext,
      extname,
      mimetypeCheck: mimetype
    });
    
    // Accept if extension is valid OR mimetype is valid (more permissive)
    if (extname || mimetype) {
      cb(null, true);
    } else {
      cb(new Error('Seules les images (JPEG, PNG, GIF, WebP) sont autorisées'));
    }
  },
});

router.post('/', (req, res, next) => {
  console.log('Upload request received');
  console.log('Content-Type:', req.headers['content-type']);
  
  upload.single('image')(req, res, (err) => {
    if (err) {
      console.error('Upload error:', err);
      // Multer error (file size, file type, etc.)
      if (err instanceof multer.MulterError) {
        console.error('Multer error code:', err.code);
        if (err.code === 'LIMIT_FILE_SIZE') {
          return res.status(400).json({ error: 'Fichier trop volumineux (max 5MB)' });
        }
        return res.status(400).json({ error: err.message || 'Erreur upload fichier' });
      }
      // Other errors (fileFilter, etc.)
      return res.status(400).json({ error: err.message || 'Erreur upload' });
    }
    
    // No file uploaded
    if (!req.file) {
      console.log('No file in request');
      return res.status(400).json({ error: 'Aucune image fournie' });
    }
    
    console.log('File uploaded successfully:', req.file.filename);
    // Success
    const imageUrl = `/uploads/${req.file.filename}`;
    res.json({ imageUrl });
  });
});

module.exports = router;

