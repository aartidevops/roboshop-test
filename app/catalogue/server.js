/**
 * RoboShop Catalogue Service (minimal test version)
 * Full source: https://github.com/roboshop-devops-project/catalogue
 *
 * This is a minimal skeleton to validate CI/CD pipeline.
 * Replace with actual roboshop catalogue code for real functionality.
 */

const express = require('express');
const mongoose = require('mongoose');

const app = express();
const PORT = 8080;
const MONGO_URL = process.env.MONGO_URL || 'mongodb://localhost:27017/catalogue';

// ── MongoDB connection ────────────────────────────────────────────────────────
mongoose.connect(MONGO_URL)
  .then(() => console.log('Connected to MongoDB'))
  .catch(err => console.error('MongoDB connection error:', err));

// ── Product schema ────────────────────────────────────────────────────────────
const productSchema = new mongoose.Schema({
  name: String,
  description: String,
  price: Number,
  category: String,
  inStock: Boolean
});
const Product = mongoose.model('Product', productSchema);

// ── Routes ────────────────────────────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({ status: 'OK', service: 'catalogue', mongo: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected' });
});

app.get('/api/catalogue/categories', async (req, res) => {
  try {
    const categories = await Product.distinct('category');
    res.json(categories);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/catalogue/products', async (req, res) => {
  try {
    const { category, page = 1, limit = 10 } = req.query;
    const filter = category ? { category } : {};
    const products = await Product.find(filter)
      .skip((page - 1) * limit)
      .limit(Number(limit));
    const total = await Product.countDocuments(filter);
    res.json({ products, total, page: Number(page), limit: Number(limit) });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/catalogue/product/:id', async (req, res) => {
  try {
    const product = await Product.findById(req.params.id);
    if (!product) return res.status(404).json({ error: 'Not found' });
    res.json(product);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── Seed sample data on first run ─────────────────────────────────────────────
async function seedData() {
  const count = await Product.countDocuments();
  if (count > 0) return;
  const samples = [
    { name: 'RoboCart Pro', description: 'Heavy duty shopping cart', price: 299.99, category: 'Carts', inStock: true },
    { name: 'PickBot 3000', description: 'Autonomous pick arm', price: 1499.99, category: 'Arms', inStock: true },
    { name: 'NavBot Mini', description: 'Compact navigation robot', price: 799.99, category: 'Navigation', inStock: false },
  ];
  await Product.insertMany(samples);
  console.log('Seeded sample products');
}

mongoose.connection.once('open', seedData);

// ── Start ─────────────────────────────────────────────────────────────────────
app.listen(PORT, () => console.log(`Catalogue service running on :${PORT}`));
