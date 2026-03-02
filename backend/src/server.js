const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

const searchRoute = require('./routes/search');

const app = express();

// ── Security ──────────────────────────────────────────
app.use(helmet());
app.use(cors());
app.use(express.json());

// Rate limit: 30 requests per minute per IP
const limiter = rateLimit({
  windowMs: 60 * 1000,
  max: 30,
  message: { error: 'Too many requests. Please wait.' }
});
app.use('/api', limiter);

// ── Routes ────────────────────────────────────────────
app.use('/api', searchRoute);

app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    message: 'SmartBuy AI Backend running!',
    version: '1.0.0'
  });
});

// ── Start ─────────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n✅ SmartBuy Backend: http://localhost:${PORT}`);
  console.log(`📡 Search API:       http://localhost:${PORT}/api/search`);
  console.log(`🔍 Health check:     http://localhost:${PORT}/health\n`);
});
