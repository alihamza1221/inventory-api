const express = require('express');
const { remainingStock } = require('./stock');

const app = express();
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'inventory-api' });
});

app.post('/stock', (req, res) => {
  const { quantity, sold } = req.body ?? {};
  try {
    res.json({ quantity, sold, remaining: remainingStock(quantity, sold) });
  } catch (err) {
    if (!(err instanceof RangeError)) throw err;
    res.status(400).json({ error: err.message });
  }
});

// Malformed JSON should also be a JSON 400, not an HTML error page.
app.use((err, req, res, next) => {
  const status = err.status ?? 500;
  res.status(status).json({ error: status < 500 ? 'invalid JSON body' : 'internal error' });
});

module.exports = app;
