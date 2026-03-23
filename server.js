const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.static('.')); // serve HTML files from same folder

const db = mysql.createPool({
  host:     'localhost',
  port:     3306,
  user:     'root',
  password: 'lavanya@2005',
  database: 'silverspoon',
  waitForConnections: true,
  connectionLimit: 10,
});

// Test connection on startup
(async () => {
  try {
    const [rows] = await db.query('SELECT 1');
    console.log('✅ Database connected successfully');
  } catch (err) {
    console.error('❌ Database connection failed:', err.message);
  }
})();



// GET all menu items (from DB)
app.get('/api/menu', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM menu_items ORDER BY category, name');
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch menu', details: err.message });
  }
});

// GET menu items by category
app.get('/api/menu/:category', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM menu_items WHERE category = ? ORDER BY name',
      [req.params.category]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch category', details: err.message });
  }
});

// POST add new menu item (admin)
app.post('/api/menu', async (req, res) => {
  const { name, category, price, description, is_available } = req.body;
  if (!name || !category || !price) {
    return res.status(400).json({ error: 'name, category, and price are required' });
  }
  try {
    const [result] = await db.query(
      'INSERT INTO menu_items (name, category, price, description, is_available) VALUES (?,?,?,?,?)',
      [name, category, price, description || '', is_available ?? 1]
    );
    res.status(201).json({ id: result.insertId, message: 'Menu item added' });
  } catch (err) {
    res.status(500).json({ error: 'Failed to add item', details: err.message });
  }
});

// PUT update menu item
app.put('/api/menu/:id', async (req, res) => {
  const { name, category, price, description, is_available } = req.body;
  try {
    await db.query(
      'UPDATE menu_items SET name=?, category=?, price=?, description=?, is_available=? WHERE id=?',
      [name, category, price, description, is_available, req.params.id]
    );
    res.json({ message: 'Menu item updated' });
  } catch (err) {
    res.status(500).json({ error: 'Failed to update item', details: err.message });
  }
});

// DELETE menu item
app.delete('/api/menu/:id', async (req, res) => {
  try {
    await db.query('DELETE FROM menu_items WHERE id=?', [req.params.id]);
    res.json({ message: 'Menu item deleted' });
  } catch (err) {
    res.status(500).json({ error: 'Failed to delete item', details: err.message });
  }
});

// ============================================================
// ROUTES — RESERVATIONS
// ============================================================

// POST create a reservation
app.post('/api/reservations', async (req, res) => {
  const { name, phone, date, time, guests, notes } = req.body;
  if (!name || !phone || !date || !time) {
    return res.status(400).json({ error: 'name, phone, date, and time are required' });
  }
  try {
    const [result] = await db.query(
      'INSERT INTO reservations (name, phone, date, time, guests, notes) VALUES (?,?,?,?,?,?)',
      [name, phone, date, time, guests || 2, notes || '']
    );
    res.status(201).json({ id: result.insertId, message: 'Reservation confirmed!' });
  } catch (err) {
    res.status(500).json({ error: 'Failed to create reservation', details: err.message });
  }
});

// GET all reservations (admin)
app.get('/api/reservations', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM reservations ORDER BY date DESC, time DESC'
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch reservations', details: err.message });
  }
});

// PUT update reservation status
app.put('/api/reservations/:id', async (req, res) => {
  const { status } = req.body; // 'pending', 'confirmed', 'cancelled'
  try {
    await db.query('UPDATE reservations SET status=? WHERE id=?', [status, req.params.id]);
    res.json({ message: 'Status updated' });
  } catch (err) {
    res.status(500).json({ error: 'Update failed', details: err.message });
  }
});

// ============================================================
// ROUTES — ORDERS
// ============================================================

// POST place an order
app.post('/api/orders', async (req, res) => {
  const { customer_name, items, total } = req.body;
  if (!customer_name || !items || !items.length) {
    return res.status(400).json({ error: 'customer_name and items are required' });
  }
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    // Insert into orders table
    const [orderResult] = await conn.query(
      'INSERT INTO orders (customer_name, total, status) VALUES (?,?,?)',
      [customer_name, total, 'pending']
    );
    const orderId = orderResult.insertId;

    // Insert each order item
    for (const item of items) {
      await conn.query(
        'INSERT INTO order_items (order_id, item_name, price, quantity) VALUES (?,?,?,?)',
        [orderId, item.name, item.price, item.qty]
      );
    }

    await conn.commit();
    res.status(201).json({ id: orderId, message: 'Order placed successfully!' });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ error: 'Failed to place order', details: err.message });
  } finally {
    conn.release();
  }
});

// GET all orders (admin)
app.get('/api/orders', async (req, res) => {
  try {
    const [orders] = await db.query('SELECT * FROM orders ORDER BY created_at DESC');
    // Attach order items to each order
    for (const order of orders) {
      const [items] = await db.query(
        'SELECT * FROM order_items WHERE order_id=?', [order.id]
      );
      order.items = items;
    }
    res.json(orders);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch orders', details: err.message });
  }
});

// PUT update order status
app.put('/api/orders/:id', async (req, res) => {
  const { status } = req.body; // 'pending', 'preparing', 'ready', 'completed'
  try {
    await db.query('UPDATE orders SET status=? WHERE id=?', [status, req.params.id]);
    res.json({ message: 'Order status updated' });
  } catch (err) {
    res.status(500).json({ error: 'Update failed', details: err.message });
  }
});

// ============================================================
// ROUTES — CONTACT
// ============================================================
app.post('/api/contact', async (req, res) => {
  const { name, email, message } = req.body;
  if (!name || !email || !message) {
    return res.status(400).json({ error: 'All fields are required' });
  }
  try {
    await db.query(
      'INSERT INTO contact_messages (name, email, message) VALUES (?,?,?)',
      [name, email, message]
    );
    res.status(201).json({ message: 'Message received. Thank you!' });
  } catch (err) {
    res.status(500).json({ error: 'Failed to save message', details: err.message });
  }
});

// GET all messages (admin)
app.get('/api/contact', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM contact_messages ORDER BY created_at DESC');
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch messages', details: err.message });
  }
});

// ============================================================
// START SERVER
// ============================================================
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🍽️  Silver Spoon server running at http://localhost:${PORT}`);
});
